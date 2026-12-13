# Lens: maintainability

Runs at `medium` and `deep`. Lens name: `maintainability`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

Then read the four Clean Code tables in the skill dir: `reference/clean-code/cc-ch1-4.md`, `cc-ch5-9.md`, `cc-ch10-13.md` and `cc-ch17.md`. Requirements, house rules, the scope tiers and R1-R8 override these tables. They are strong defaults, not gates. Do not apply these mechanically: the Boy Scout rule (no cleanup outside the change), removal of retained (pre-existing) commented-out code, G25 magic numbers (self-evident literals are fine), G36 Demeter (no forwarding wrappers per hop). Use the "Anti-over-engineering signals" sections (in `cc-ch17.md`: "Smells that are themselves over-engineering risks when applied mechanically") to limit your findings as much as to raise them.

## Finds

- Unclear naming, long or nested functions, duplication, dead code, ad-hoc branches in unrelated flows, logic in the wrong layer, files pushed past a size threshold (the project's norm, or about 500 lines).
- **Speculative abstraction, configuration or flags introduced by the diff (R1, R4)**:
  - **R1 Speculative abstraction**: a new interface/abstract class/factory/strategy/DI with a single implementation and no test or volatile-dependency reason. A single stable switch is fine; flag only repeated switches on the same selector.
  - **R4 Generalization without evidence**: a new parameter, flag, config, extension point or reusable structure without evidence. Evidence is one of: (a) the requirements say so; (b) a developer note says so; (c) a second real use exists, or the codebase has an established pattern of reuse for this kind of code; (d) a sibling issue names it.
  - Check the evidence before reporting: search the codebase for other implementations, uses and an established pattern, and read the requirements and notes. A requirement or house rule that explicitly demands the abstraction or reuse overrides R1 and R4: then do not report it.
  - Confidence: once the checks hold (no second implementation, no test double, no requirement, rule or volatile dependency calling for it), the rule matches exactly, so rate it 90+ as the common rules say. An older abstraction of the same shape that also has a single implementation is no reason to rate lower.
  - The fix for such a finding removes the speculative layer (e.g. inline the single implementation and drop the interface), when that makes the diff smaller or simpler.
- Do not raise a finding whose only fix would fail one of these rejection tests:
  - **R5 Mechanical DRY**: merging blocks that change for different reasons (rule of three as counterweight).
  - **R8 Taste-only**: formatter/linter territory, or subjective smells with no concrete gain.
- Comments that restate the code, stale comments, and commented-out code introduced by the diff. Unclear code is fixed by renaming, extracting or restructuring, never by adding a comment; a comment is legitimate only for a "why" the code cannot express, or a warning. Doc comments (Javadoc and the like) are expected only on public or reused surface. House rules override this comment and doc policy where they say otherwise.

`rule_id`: `R1` or `R4` for speculative structure; the Clean Code id where the ch.17 table has one (e.g. `G5`, `C3`, `F4`); otherwise a short slug of the table rule (e.g. `cc-function-size`).
`category`: `over-engineering` for R1 and R4 findings; `readability` for the rest.
`severity`: usually `medium` for speculative structure and logic in the wrong layer, `low` for naming and comments.

## Must NOT report

- Restructuring beyond the diff.
- Rename-only nits that don't aid understanding.
- Correctness bugs, house-rule violations, missing tests or stale docs: other lenses cover them.
