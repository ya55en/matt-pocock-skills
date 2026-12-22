# Triage on topdeck

Everything in [SKILL.md](SKILL.md) and [OUT-OF-SCOPE.md](OUT-OF-SCOPE.md) holds on topdeck, read through two docs: `docs/agents/triage-labels.md` maps each role to a status, a tag or the Taker, and `docs/agents/issue-tracker.md` gives every command (identity, references, the buckets, moving between roles, rejecting, reviving, out of scope). Use the commands and filters they give; if one you need is not there, check `topdeck <command> --help` before you act, and tell the maintainer what was missing.

What the skill's words mean on topdeck:

- **A label, or applying a role**: make the issue match the mapping.
- **A PR**: there are none, so the PR deltas don't apply.
- **A comment or a brief**: a topdeck comment on the issue, still opening with the disclaimer.
- **Close**: the tracker doc's Reject, then its Cancelled blockers.
- **Reopening a `wontfix` issue**: the tracker doc's reviving step, which removes `wontfix`.

## The out-of-scope knowledge base

It is not a directory but the documents tagged `oo-scope` (the tracker doc's Out of scope). OUT-OF-SCOPE.md holds, with these replacements:

- **A file** is a document tagged `oo-scope`, one per concept. Its title names the concept ("Dark mode"); its body is the file's text without the "Prior requests" list.
- **Prior requests** are the issues related to the document. `topdeck show D<m>` lists them.
- **Checking** means reading every `oo-scope` document.
- **Appending** a request, or writing a new document, means relating the issue that asked to it.
- **Mentioning** the decision in the closing comment means naming the document, `D<m>`.
- **Deleting** a file, when the maintainer reconsiders, means archiving the document, so that its reasoning stays readable but it no longer counts as a rejection.
