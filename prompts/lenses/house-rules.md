# Lens: house-rules

Runs at every level. Lens name: `house-rules`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

Violations of the house-rules digest, citing the exact rule and its source file.

How to work: go through the digest rule by rule and check the reviewable content against each one. The digest is the only rulebook: do not re-read the project's rules files to find more rules.

- `rule_id`: the rule's citation exactly as the digest writes it (e.g. `CLAUDE.md#1`).
- `category`: always `house-rule`. When the violation also breaks behavior, say so in `evidence` (with the failing scenario) and set `severity` by that harm.
- `evidence`: `file:line`, the rule text as quoted in the digest, and its source file.
- A rule that a requirement contradicts: the requirement wins. Do not report it.

## Must NOT report

- Unwritten rules: conventions you infer from the code but the digest does not state.
- Rules explicitly silenced in code (a suppression comment or annotation that names the rule).
- Tool or agent-behavior instructions (how an assistant should behave, which commands to run), even if the digest lists them.
