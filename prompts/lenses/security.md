# Lens: security

Runs at `medium` and `deep` (a basic security review). Lens name: `security`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

Injection, authentication and authorization gaps, secrets, unsafe deserialization and unsafe input handling in changed code.

How to work: find where outside input enters the changed code (requests, messages, files, environment, deserialized data) and follow it to where it is used (queries, commands, paths, templates, redirects, permission checks). A finding needs the reachable path: entry point, the steps, and the unsafe use.

- `rule_id`: a short slug (`sql-injection`, `missing-authz`, `hardcoded-secret`, `unsafe-deserialization`, `path-traversal`), or the house rule if the digest has a security rule.
- `category`: `security`.
- `evidence`: `file:line` of the unsafe use, and the path from the input to it.

## Must NOT report

- Generic hardening advice.
- Risks with no reachable path.
