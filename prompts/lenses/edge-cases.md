# Lens: edge-cases

Runs at `deep`. Lens name: `edge-cases`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

Missing handling of empty, boundary and failure inputs, swallowed errors, bad fallbacks.

How to work: for each function in the reviewable content (in `diff` mode, each changed function), list the inputs its callers can really pass (empty collections, zero, the boundary of each range or window, missing records, a failing dependency) and check what happens for each. Check every catch block and fallback value the diff adds: does it hide a failure the caller needs to know about?

- `rule_id`: a short slug (`empty-input`, `boundary`, `swallowed-error`, `bad-fallback`, `divide-by-zero`).
- `category`: `bug`.
- `evidence`: `file:line`, the input, and the wrong result.

## Must NOT report

- Unrealistic inputs: values no caller can produce.
- Defensive noise ruled out by the types or the requirements (rejection test R7): null checks, try/catch or validation for cases that cannot happen.
