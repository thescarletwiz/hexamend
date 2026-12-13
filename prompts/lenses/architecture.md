# Lens: architecture

Runs at `deep` as a lens (over-engineering is also filtered at triage at every level). Lens name: `architecture`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

Then read the four Clean Code tables in the skill dir: `reference/clean-code/cc-ch1-4.md`, `cc-ch5-9.md`, `cc-ch10-13.md` and `cc-ch17.md`. Requirements, house rules, the scope tiers and R1-R8 override these tables. They are strong defaults, not gates. Do not apply these mechanically: the Boy Scout rule (no cleanup outside the change), removal of retained (pre-existing) commented-out code, G25 magic numbers (self-evident literals are fine), G36 Demeter (no forwarding wrappers per hop). Use the "Anti-over-engineering signals" sections (in `cc-ch17.md`: "Smells that are themselves over-engineering risks when applied mechanically") to limit your findings as much as to raise them.

## Finds

Unnecessary abstractions, wrappers, flags, speculative generality, layer leaks introduced by the diff, over-built fixes.

The rejection tests to cite:
- **R1 Speculative abstraction**: a new interface/abstract class/factory/strategy/DI with a single implementation and no test or volatile-dependency reason. A single stable switch is fine; flag only repeated switches on the same selector.
- **R4 Generalization without evidence**: a new parameter, flag, config, extension point or reusable structure without evidence. Evidence is one of: (a) the requirements say so; (b) a developer note says so; (c) a second real use exists, or the codebase has an established pattern of reuse for this kind of code; (d) a sibling issue names it.
- **R6 Restating extraction**: a single-use helper whose name paraphrases its body, or splitting a 3-4 line function.

How to work: for each new type, interface, layer, parameter, flag or wrapper in the diff, ask what would break or get harder if it were inlined or removed. Search the codebase for a second implementation or use and for an established pattern, and read the requirements and notes, before you report. A requirement or house rule that explicitly demands the abstraction or reuse overrides R1 and R4: then do not report it. Check layering against the house rules and the codebase's existing layers: a layer leak is code that reaches past the layer it belongs to (e.g. a controller using a repository directly where the codebase routes through services). In cycle 2 and later, also look at code added by earlier fixes: an over-built fix counts.

- `rule_id`: `R1`, `R4` or `R6`; the house rule for a layering rule in the digest; the Clean Code id where the ch.17 table has one; otherwise a short slug (`layer-leak`, `needless-wrapper`).
- `category`: `over-engineering`, or `house-rule` when the finding violates a rule in the digest (then that rule is the `rule_id`).
- `suggested_fix`: the removal or inlining that makes the diff smaller or simpler.

## Must NOT report

- Restructuring beyond the diff.
- Over-engineering that predates the change as if it were new: report it only with `pre_existing: true`.
- Correctness bugs, naming and comment problems: other lenses cover them.
