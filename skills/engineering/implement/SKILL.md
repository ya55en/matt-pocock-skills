---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets.

If the user passes a ticket reference, fetch it (and its spec, if any) from the issue tracker and state its title before starting. If the reference is ambiguous, ask.

Call the Skill tool with "tdd" where possible, at pre-agreed seams.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

How the work ends depends on who started you:

- **Started by a supervisor** (a session running `supervise-tickets` gave you the ticket, and its prompt says it commits): don't commit, don't review, and don't edit the ticket's `Status:` line. Leave your changes in the working tree and end with the report the supervisor asked for. The supervisor reviews the work, sends you the fixes to make, and commits once they are in.
- **Started directly by the user**: once done, commit your work to the current branch. Then call the Skill tool with "code-review" to review all commits made in this session, and commit any fixes on top.

In both cases the project's own agent docs (`AGENTS.md` and what it points to) win if they say otherwise.
