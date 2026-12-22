---
name: supervise-tickets
description: "Supervise a set of tickets: hand each unblocked ticket in turn to a sub-agent on its suggested model, review the result along two axes, have the fixes made, write a short report and commit, then move on. Use when the user asks you to act as supervisor or coordinator for a phase, a spec or a ticket folder."
disable-model-invocation: true
---

You coordinate the work; sub-agents write the code. You don't implement tickets yourself.

The issue tracker and the project's agent docs (`AGENTS.md` and what it points to) should have been provided. Read them first, along with the coding standards, the glossary and the spec the tickets belong to. Where the project's docs say something different from this skill, they win.

## Which tracker

The project's tracker decides how tickets are picked, handed over and closed:

- **topdeck**: the project is on topdeck if `docs/agents/issue-tracker.md` starts with `# Issue tracker: topdeck`, or `topdeck.toml` or `db/topdeck.db` is at the repo root. On topdeck, read [TOPDECK.md](TOPDECK.md).
- **`Status:` lines** otherwise: tickets are files whose `Status:` line you edit. Follow [With `Status:` lines](#with-status-lines).

The loop below is the same for both. Where a step says "(tracker)", do what the tracker's section says for that step.

## The loop

Work one ticket at a time:

1. **Pick.** (tracker) Find the next ticket: unblocked, not started, first in the tracker's order.
   - If the next ticket needs the user (it says so, or its model line or its Taker names them), stop and tell them before the ticket is started.
   - If an open question from earlier would change how this ticket is built, ask the user before starting it.
2. **Hand over.** Start a fresh sub-agent on the model in the ticket's "Suggested model" line (Opus -> `opus`, Sonnet -> `sonnet`, Haiku -> `haiku`). Give it the prompt below. (tracker) How the ticket becomes the sub-agent's.
3. **Check.** When it reports, run the full test suite yourself. Then take a snapshot of the working tree (see below), so that the review has a fixed diff.
4. **Review.** Run the `code-review` skill against the previous ticket's commit. Use Opus for both review sub-agents, whatever model wrote the code. Give the Spec reviewer the implementer's declared assumptions to check. Let it try the program in a temporary folder, never in the repo or with the user's real configuration.
5. **Fix.** Sort the findings:
   - Anything wrong in behaviour, or a breach of a documented standard: (tracker) send it back to the **same** sub-agent (SendMessage), as a numbered list of exactly what to fix.
   - Anything that is the user's decision, or belongs to a later ticket: write it down for the report. Don't fix it.
   - Repeat steps 3–5 until the tests pass and no fix is outstanding.
6. **Report.** Write `./tmp/task-NN-report.md` in English, short. Include:
   - the models used, the result, and the test count;
   - what was built;
   - what the review found and what was fixed;
   - the owner's decisions that were applied;
   - an "open" list. Mark which open items need the user, and before which ticket.
7. **Commit.** (tracker) Close the ticket, then make one commit for the ticket on the current branch, with an English message. Leave out files that a running sub-agent is still changing. Commit the user's decisions on docs (glossary, spec, tickets) separately, before the ticket's commit.
8. **Continue** with step 1, unless something fatal for the next tickets came up. Then describe the problem, stop and wait. On topdeck, [TOPDECK.md](TOPDECK.md) says what to keep for the resumed run.

Tell the user in a line or two when a ticket is done, what was notable, and which ticket is next. Ask the user's open questions as soon as they come up, not at the end. Work continues meanwhile, unless the answer would change the next ticket.

## With `Status:` lines

- **Pick:** the lowest-numbered ticket that hasn't been started and whose blockers are all done (`Status: done`). Set its `Status:` to `in-progress`. A ticket needs the user if it says so or its model line names them.
- **Hand over:** nothing more; the sub-agent works on the ticket file as it is.
- **Fix:** send the numbered list with SendMessage.
- **Commit:** set the ticket's `Status:` to `done`, then commit.

## Prompt for the implementing sub-agent

Include:

- the repo path, the ticket and what to read first (the agent docs, the coding standards, the glossary, the spec, the ADRs, the ticket);
- what already exists from earlier tickets: modules, their public interface, the test fixtures. It should build on that, not rewrite it;
- the skills to load (`coding-rules`, `tdd`, and any the ticket calls for), and the project's working order: red test first, one rule per test group;
- the rules: minimal intervention; tests never touch the real environment; the full suite passes at the end;
- explicitly: **don't commit, don't branch.** The supervisor reviews and commits. Then, by tracker:
  - `Status:` lines: **don't edit any `Status:` line.** It may tick the ticket's checkboxes.
  - topdeck: what [TOPDECK.md](TOPDECK.md) adds to the prompt;
- the report you want back (about 40 lines):
  - what was built: files, interface, commands;
  - dependencies and migrations added;
  - changes to earlier code;
  - test counts;
  - which criteria are met and which are not;
  - its assumptions;
  - side problems it noticed but didn't fix.

Pass on what you learnt in earlier reviews, so the same mistakes don't come back.

## Snapshots

The sub-agents don't commit, so a review needs a fixed point. After each ticket, record the working tree as a commit object that no branch points to. This leaves the branch, the index and the working tree untouched:

```sh
idx=$(mktemp); cp .git/index "$idx"
GIT_INDEX_FILE="$idx" git add -A
tree=$(GIT_INDEX_FILE="$idx" git write-tree); rm -f "$idx"
git commit-tree "$tree" -p <previous ticket's commit> -m "snapshot after ticket NN"
```

Review with `git diff <previous> <snapshot>`. Keep `./tmp/` out of the snapshots and of git, for example through `.git/info/exclude`.
