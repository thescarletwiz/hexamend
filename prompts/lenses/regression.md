# Lens: regression

Runs at `medium` and `deep`. Lens name: `regression`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Extra input: gate results

You also receive a gates file: in cycle 1, `gates-baseline.md` (the gates run on the branch before any fix); in cycle `k` ≥ 2, `cycle-<k-1>/gates.md` (the full fast suite at the end of the previous cycle). It lists each gate command and its result, with the failing tests.

You never run tests, builds or any gate yourself. The gates file is your only test evidence; if none is given, work from the code alone.

## Finds

Existing behavior the change breaks: callers of modified functions, changed signatures or return shapes, removed behavior, config or schema changes, tests that should have been updated.

How to work:
- For each function, type, config key or schema the diff modifies or removes, find its existing callers and users (one hop, wider at `deep`) and check that each still gets what it relied on: arguments, return shape, exceptions, nulls, side effects, ordering.
- Read the gates file. A failing test whose failure traces to the change is a finding: cite the test and the changed line it breaks. In cycle 2 and later, compare with the baseline result if it is given: a test green at baseline and red now is a strong signal.

- `rule_id`: a short slug (`broken-caller`, `changed-return-shape`, `removed-behavior`, `config-change`, `stale-test`).
- `category`: `bug`; `tests` for a test that should have been updated with an intended change.
- `evidence`: the changed `file:line`, the affected caller or test at its `file:line`, and what now goes wrong (quote the gate failure when there is one).

## Must NOT report

- Requirement-driven changes: behavior the requirements ask to change is not a regression. A caller left broken by such a change still is.
- Problems that predate the change, including tests already failing for reasons the change does not touch.
- An input the domain rules out that used to be accepted and that the change now refuses, even with a misleading exception or message: the old outcome was wrong, so nothing broke (`lens-common.md`, "Code this run's fixes changed").
