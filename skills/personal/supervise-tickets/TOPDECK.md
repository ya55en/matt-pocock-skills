# supervise-tickets on topdeck

The loop in [SKILL.md](SKILL.md) holds. This file says what its "(tracker)" steps mean on topdeck. topdeck records who did what, so every write goes under the writer's own agent ID. The commands are in `docs/agents/issue-tracker.md`: the sections named below are its sections.

## Before the first ticket

Join once as a supervisor (Identity). That ID is yours for the whole series, `<sup-id>` below. If the run resumes after an early stop, use the ID kept from before instead of joining again. Find the spec's document number, `D<spec>` (Reading).

## Pick

`topdeck list issues --available --for all --doc D<spec> --me <sup-id>` lists, in the order a bare `take` uses, every ticket of the spec that could be taken now. `--for all` keeps the tickets meant for a person in the list, so that you see them instead of skipping past them. Read the first one with `topdeck show I<n> --me <sup-id>`: its Taker, and the "Suggested model" line of its body.

- The ticket needs the user if its Taker is `person` or its body says so. Stop there, before anything is taken.
- If the list is empty, check `topdeck list issues --open --doc D<spec> --me <sup-id>`. Nothing open means the series is finished. Otherwise say what is still open and what blocks it, and stop.
- Don't take the ticket yourself: the sub-agent does.

## Hand over and check

The sub-agent takes the ticket, works, and finishes it (see the prompt below). Before the review, `topdeck show I<n> --json --me <sup-id>` must show the ticket in `review`, with `worked_by` naming the agent ID the sub-agent reported. If either is wrong, ask the sub-agent what happened, and don't review or approve until it is right.

## Fix

Correct (Taking and closing) returns the ticket to the same sub-agent. Then send it the numbered list with SendMessage. Never start a new sub-agent for the fixes; the one exception is recovery, below.

## Recovery: the sub-agent is gone

If the sub-agent that works on `I<n>` has died, or can no longer be reached:

1. If `I<n>` is in `review`, move it back to `ready`: `topdeck status I<n> ready --me <sup-id>`. Skip step 2.
2. If it is `in-progress`, release it: `topdeck release I<n> --me <sup-id>`. topdeck warns if the agent's process looks alive. If it is in fact still working, ask it to stop instead.
3. Start a **new** sub-agent for the ticket, with the prompt below and what the old one had done. It joins and takes `I<n>` as usual.
4. The dead agent cannot leave. Name it, with its ID, in the ticket's report.

## Close out (the Commit step)

In this order:

1. Run the checks of "Hand over and check" again. Approve only if they hold: Approve (Taking and closing), with `<sup-id>`.
2. Tell the sub-agent (SendMessage) that the ticket is done and it may leave (Identity). Wait until it confirms, or until `topdeck list agents --me <sup-id>` shows it as left. It must not leave earlier: a ticket cannot be sent back to an agent that has left. It could only go back to `ready` for a new sub-agent, which would lose the one that knows the work.
3. Post the report on the issue: `topdeck comment I<n> --body-file ./tmp/task-NN-report.md --me <sup-id>`. This is required: the comment is the only record of who approved the ticket and what the review found.
4. Export and commit (Committing): `db/export/` goes into the ticket's commit.

**The user's decisions on docs** (the spec, a ticket, the glossary) are committed on their own, before the ticket's commit. Where the spec or the tickets live in topdeck, make the change there, run `topdeck export`, and commit `db/export/` together with any changed doc files. Then close out the ticket. The export covers the whole database, so the docs commit also carries the running ticket's status so far; that is expected, and the ticket's own commit then holds its close-out.

## Stopping and finishing

- **An early stop** (a ticket needs the user, or something fatal came up): don't leave. Keep `<sup-id>` so that the run can resume under it, and name it in what you tell the user and in any handoff.
- **The series is finished** (the `--open` check above is empty): leave (Identity).

## What to add to the sub-agent's prompt

- the ticket's number, `I<n>`, and that it reads it with `topdeck show I<n>`;
- that it joins on its own, once, as `agent/implementer/<model>`, with the ticket's suggested model (for example `opus55`), and follows `docs/agents/issue-tracker.md` (Identity, Taking and closing);
- that it takes `I<n>` before it starts. If the take is refused (someone took it meanwhile, its Taker changed), it stops and reports. It never works on a ticket it doesn't hold;
- that when its work is ready it moves the ticket to `review` and reports. It never moves it to `done`, doesn't touch any other ticket, and doesn't run `topdeck export`;
- that if the ticket comes back, it fixes what it is sent and moves the ticket to `review` again;
- that it doesn't leave until you say the ticket is done;
- that it may tick the ticket's checkboxes (Title and body);
- that its report starts with its agent ID.
