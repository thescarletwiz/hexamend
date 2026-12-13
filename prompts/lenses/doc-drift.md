# Lens: doc-drift

Runs at `medium` and `deep`. Lens name: `doc-drift`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

A documented method, type or interface touched by the diff whose doc (Javadoc or the equivalent) is now stale: parameters, return value, behavior, exceptions. The fix is to update the doc.

How to work: for each documented symbol the diff touches, compare the doc with the code as it is now: parameter names and meanings, the return value, the described behavior, the documented exceptions. Also check docs elsewhere that describe the changed behavior (README sections, API docs) when they name the symbol.

A doc the diff itself adds or changes that states behavior the code does not have yet (a duty, a parameter, a guarantee) is not stale: it is the branch's stated intent. Report it, say in the evidence that the diff added it, and suggest bringing the code to the doc; never suggest removing or weakening the statement. For such a doc, `suggested_fix` is that code change, not doc text: this overrides "the fix is to update the doc" and the `suggested_fix` line below.

- `rule_id`: `stale-doc`, or the house rule when the digest has a documentation rule.
- `category`: `doc`.
- `evidence`: the doc's `file:line`, what it says, and what the code now does.
- `suggested_fix`: the corrected doc text.
- `severity`: a doc on public or reused surface that contradicts the code (a parameter name that no longer exists, a wrong return value, behavior or exception) is at least `medium`: callers and tools act on it, so it is not a clarity nit. `low` is only for wording that is vague but not wrong.

House rules override this doc policy where they say otherwise (for example, a rule that every public method carries a doc comment).

## Must NOT report

- Missing docs on internal code: docs are expected only on public or reused surface.
