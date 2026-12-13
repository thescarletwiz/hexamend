# Lens: requirements

Runs at every level. Lens name: `requirements`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

Unmet, partial or contradicted acceptance criteria. Silence in the spec is judged by reasonable-user expectation.

How to work: take each `AC-n` in the requirements record and find the code that implements it. Check that it does what the criterion says on its normal path and its stated limits (dates, counts, windows, empty results). Check also the non-goals and the listed contradictions: code that does what a non-goal excludes is a contradiction. A listed contradiction's `conservative reading:` is the requirement for the code it names, whatever the clashing criterion says: code that departs from it, a fix of this run included, is a finding on the criterion the reading keeps (name the fix in `evidence`). A `developer answer:` on a contradiction's line replaces its `conservative reading:`, also when both are written there: the answer is then the requirement for that code, and code that follows the answer is no finding, whatever the reading or the clashing criterion says.

- `rule_id` and `requirement_ref`: the `AC-n`.
- `category`: `requirement-gap`.
- `evidence`: the criterion text, the `file:line` that falls short, and the input that shows it.
- When the spec is silent, report only what a reasonable user of this feature would clearly expect, and say in the evidence that the spec is silent.

## Must NOT report

- Scope creep as a bug: code that does more than asked belongs to the architecture and over-engineering checks.
- Unrelated improvements.
- Behavior the requirements intend, even if you would design it differently. Where criteria clash, the recorded developer answer, or else the conservative reading, says what they intend.
