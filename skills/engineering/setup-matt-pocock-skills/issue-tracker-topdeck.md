# Issue tracker: topdeck

Issues, specs and other documents for this repo live in topdeck, a local tracker whose database is `db/topdeck.db` in this repo. Use the `topdeck` command for all operations; `topdeck <command> --help` gives every option. The vocabulary (Issue, Document, Taker, Available, Point of view, Open) is topdeck's own. `triage-labels.md` says which statuses, tags and Taker stand for each triage role; this file gives the commands.

In the commands below, `<id>` is your agent ID, `<reviewer-id>` the reviewer's or supervisor's, and `I<n>`, `I<m>`, `D<n>` are issue and document numbers.

## Identity

- **Join once per agent.** `topdeck join --as agent/<role>/<model>`, for example `topdeck join --as agent/coder/opus55`, prints your agent ID. Give `--me <id>` on every command that reads or changes issues, documents and comments. The project commands (`init`, `import`, `export`, `ui`, `alias`) take none. Your shell keeps no variables between commands, so write the ID out each time.
- **A sub-agent joins on its own**, with its own role and model, and uses its own ID, never its parent's.
- **A supervisor joins with the role `supervisor`**: `topdeck join --as agent/supervisor/<model>`. Of the agents, only a supervisor may release an issue another agent holds (`topdeck release I<n> --me <id>`).
- **Leave when your work is finished**: `topdeck leave --me <id>`. It is refused while you hold an issue. An issue cannot be sent back to an agent that has left, so a worker leaves only once its issue is `done`. If it left earlier, the issue can only go back to `ready`, for another worker (Correct).
- Inside an agent harness every write is an agent's, and a person's identity is refused. A person writes only from their own terminal.

## References

Refer to entries as `I12` (issue), `D31` (document) and `C245` (comment), in commands, bodies, comments and commit messages. Never write `#12`.

## Publishing

- **A spec** is a document tagged `spec`: `topdeck new doc "<title>" --tag spec --body-file <file> --me <id>` prints its number, `D<n>`. A document has no status and no Taker, so a triage role asked for on a spec does not apply.
- **Tickets** are `ready` issues related to their spec. Publish blockers first, so that each ticket can name them:

  ```
  topdeck new issue "<title>" --status ready --taker agent --doc D<n> --blocked-by I<n> --blocked-by I<m> --body-file <file> --me <id>
  ```

  - `--taker agent` for `ready-for-agent`, `--taker person` for `ready-for-human`. `--blocked-by` and `--doc` are repeatable.
  - Tickets get no parent: they are related to the spec with `--doc` instead. This overrides `to-tickets`' rule to make each ticket a sub-issue of the source issue.
  - The status is the issue's own, not a body line: `to-tickets`' `**Status:** ready-for-agent` becomes `--status ready --taker agent`. Leave the template's "Parent" and "Blocked by" sections out too: `--doc` and `--blocked-by` record them.
  - "Suggested model" is a line of the body, for example `**Suggested model:** Opus 5.5`.
- **Anything else** (a bug report, a request): `topdeck new issue "<title>" --tag need-triage --body-file <file> --me <id>`. A new issue is a draft unless `--status ready` is given.

## Reading

- **One entry**: `topdeck show I<n> --me <id>` gives its status, Taker, tags, relations (`blocked by`, `blocks`, documents, parent), holder and comments. Add `--json` for every field.
- **Lists**: `topdeck list issues --me <id>`. Filters combine: by status (`--status`, repeatable, or `--open`), by tag (`--tag`, `--no-tag`), by Taker, `--parent I<n>`, `--doc D<n>`, and `--available` for exactly what a bare `topdeck take` would consider, from your Point of view (`--for` names another). Blocked issues are marked `blocked`. See `topdeck list --help`.
- **Documents**: `topdeck list docs --tag spec --me <id>`.
- **Search**: `topdeck search <words> --me <id>`, with the same status and tag filters (`topdeck search --help`).

## Changing an issue

- **Comment**: `topdeck comment I<n> "<text>" --me <id>`, or `--body-file <file>` for a longer one. Comments never change; correct one with a new comment and `--replaces C<n>`.
- **Tags, Taker, status**: `topdeck tag I<n> --add <tag> --remove <tag> --me <id>`, `topdeck taker I<n> agent --me <id>`, `topdeck status I<n> ready --me <id>`.
- **Blockers and documents**: `topdeck blockers I<n> --add I<m> --me <id>`, `topdeck docs I<n> --add D<n> --me <id>`; `--remove` takes them away.
- **Title and body**: `topdeck fetch I<n> --me <id>` writes `tmp/<id>/I<n>.md`; edit it, then `topdeck save tmp/<id>/I<n>.md --me <id>`.

## Taking and closing

- **Take**: `topdeck take I<n> --me <id>`, or a bare `topdeck take --doc D<n> --me <id>` for the most urgent Available issue of that spec. A bare take that finds nothing exits with 3. An issue whose Taker is `person` is refused to an agent: tell the user instead.
- **Give up**: `topdeck release I<n> --me <id>` makes it `ready` again.
- **Finish**: a worker always finishes with `topdeck status I<n> review --me <id>`, and never moves its own issue to `done`, even though topdeck would let it go straight from `in-progress` to `done`.
- **Approve**: `topdeck status I<n> done --me <reviewer-id>`. Only the reviewer or the supervisor does this.
- **Correct**: `topdeck send-back I<n> --me <reviewer-id>` returns it to `in-progress` under its worker, who fixes it and moves it to `review` again. If the worker has left, `topdeck status I<n> ready --me <reviewer-id>` puts it back for another worker to take. The worker itself can make neither move.
- **Reject** (`wontfix`):

  ```
  topdeck comment I<n> "<why it will not be done>" --me <id>
  topdeck tag I<n> --add wontfix --remove need-triage --remove need-info --me <id>
  topdeck status I<n> cancelled --me <id>
  ```

- **Cancelled blockers**: a cancelled issue still blocks the issues waiting for it. When you cancel `I<n>`, take it out of each issue `I<m>` listed under `blocks:` in `topdeck show I<n> --me <id>`: `topdeck blockers I<m> --remove I<n> --me <id>`.

## Triage

The buckets of `/triage` (their meaning is in `triage-labels.md`):

| Bucket | Command |
| --- | --- |
| Unlabeled | `topdeck list issues --status draft --no-tag need-triage --no-tag need-info --me <id>` |
| `needs-triage` | `topdeck list issues --status draft --tag need-triage --me <id>` |
| `needs-info` | `topdeck list issues --status draft --tag need-info --me <id>`, then `topdeck show I<n> --json --me <id>` to see whether comments came after the last triage notes |

Lists come by priority, then number. Show each bucket oldest first: order it by number, lowest first (for example by `id` in `--json`).

Moving between roles:

- to `needs-info`: `topdeck tag I<n> --add need-info --remove need-triage --me <id>`, with the triage notes as a comment;
- back to `needs-triage`: `topdeck tag I<n> --add need-triage --remove need-info --me <id>`;
- to `ready-for-agent` or `ready-for-human`: `topdeck tag I<n> --remove need-triage --remove need-info --me <id>`, then `topdeck taker I<n> agent --me <id>` (or `person`), then `topdeck status I<n> ready --me <id>`;
- to `wontfix`: as in **Reject** above;
- reviving a `wontfix` issue: `topdeck status I<n> draft --me <id>`, then `topdeck tag I<n> --remove wontfix --add need-triage --me <id>`, since a revived issue keeps its tags;
- the category: `topdeck tag I<n> --add bug --me <id>` or `--add feat`.

## Out of scope

The out-of-scope knowledge base is the documents tagged `oo-scope`, one per concept, related to the issues that asked for it. It replaces `.out-of-scope/*.md`.

- Find: `topdeck list docs --tag oo-scope --me <id>`, or `topdeck search <words> --kind document --tag oo-scope --me <id>`.
- Write: `topdeck new doc "<concept>" --tag oo-scope --body-file <file> --me <id>`, then relate each issue that asks for it: `topdeck docs I<n> --add D<n> --me <id>`.
- Withdraw, when the maintainer reconsiders: `topdeck archive D<n> --me <id>`. An archived document is left out of `list docs` and of `search` unless `--archived` is given.

## Committing

The database is not committed; its export is. Before each commit, run `topdeck export` and add `db/export/` to the commit.

## Pull requests as a triage surface

**PRs as a request surface: no.** This repo has no pull requests and no external contributors: triage covers topdeck issues only.

## When a skill says "publish to the issue tracker"

Create a document tagged `spec` for a spec, and `ready` issues for tickets, as in **Publishing** above.

## When a skill says "fetch the relevant ticket"

Run `topdeck show I<n> --me <id>`. The user may say `I12` or just `12`.

## Wayfinding operations

Not set up for topdeck yet: don't run `/wayfinder` on this tracker.
