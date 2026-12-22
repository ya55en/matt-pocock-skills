# Triage Labels: topdeck

The skills speak in terms of canonical triage roles. topdeck has no labels: each role is a status, a tag or a Taker of an issue. This file maps the roles to them.

| Canonical role        | In topdeck                                       |
| --------------------- | ------------------------------------------------ |
| `needs-triage`        | draft + tag `need-triage`                        |
| `needs-info`          | draft + tag `need-info`                          |
| `ready-for-agent`     | ready + Taker `agent`                            |
| `ready-for-human`     | ready + Taker `person`                           |
| (plain ready)         | ready + Taker `anyone`                           |
| `wontfix`             | cancelled + tag `wontfix` + a comment saying why |
| `bug` / `enhancement` | tags `bug` / `feat`                              |

- The category is `bug` or `feat` only. The other issue tags are free and say nothing about triage.
- "Unlabeled" means a draft issue with neither `need-triage` nor `need-info`: one that was never triaged, so the buckets match the triage process exactly.
- Only the `triage` skill keeps the triage tags consistent; topdeck does not check them.

When a skill mentions a role (e.g. "apply the AFK-ready triage label"), make the issue match the right-hand column. `docs/agents/issue-tracker.md` gives the commands.
