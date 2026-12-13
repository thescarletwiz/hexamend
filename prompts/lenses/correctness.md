# Lens: correctness

Runs at every level. Lens name: `correctness`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

Logic errors, wrong conditions, null and off-by-one errors, races, wrong API use, broken control flow; each with a concrete failure scenario.

How to work: for each function in the reviewable content (in `diff` mode, each changed function), trace its paths with concrete values: the first and last element, zero, one, many, null where the types allow it, and the failure path of every call it makes. Test every guard and validation at its bound: the value right at it (0 for `< 0`, the limit for `< max`) must land on the side the domain needs; a guard that lets through a value the domain rules out just as much (a sampling interval of zero seconds, an empty sensor id) is a `wrong-condition`. Such a finding is wrong behavior, never `low`: severity by its outcome (at least `medium` when the invalid value is stored or acted on). Its confidence follows your trace: a guard message or name that covers only one side ("interval must not be negative") shows what the author thought of, not that the bound value is allowed; the only open assumption is the domain rule, which the value's meaning settles (a zero-second sampling interval, an empty sensor id), so rate it 80 or more unless the requirements, docs or tests allow the value. That rule is for a guard the code already has, not for one this run's own fix added (an uncommitted edit named in the ledger): such a guard's bound was set from that fix's evidence, so report a further value at it only with new evidence of the kinds below, never by the bound rule or the value's meaning alone. Where a function has no guard, report a missing one only for values with a concrete failure you trace (a negative interval that schedules the next reading in the past), and propose a guard for those values only: the value's meaning alone is no evidence for a new guard, and a doc that defines the result at the bound ("true when at least {@code n} readings are buffered" holds for 0) allows that value. Read the callees you rely on instead of guessing their contracts, and report a failure a callee swallows (a `catch` that drops it) as a finding, `pre_existing` `true` when older.

Run the bound check on every guard and validation the code already has in the reviewable content, whether or not the requirements, the commit subject or the notes mention that code: with no acceptance criteria, or criteria that never name it, the code's own guards and the values' meaning are the spec. Under `related-scope=fix-all` this covers each guard in the related tier too, first among them a caller's check of the input it passes into the scope (an `amount < 0` check on a request field before the caller hands it to the scope): test it at its bound like a guard in the scope, and report it on that caller's own line even when a callee also checks the value. Before you return, go over every guard you read, scope and related tier, and confirm you tested each at its bound.

- `rule_id`: a short slug for the defect (`off-by-one`, `null-deref`, `wrong-condition`, `race`, `wrong-api-use`, `lost-update`).
- `category`: `bug`.
- `evidence`: `file:line` and the scenario: the input or state, what the code does, and what it should do.

## Must NOT report

- Hypotheticals without a concrete scenario.
- Style.
