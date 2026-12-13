# Lens: tests

Runs at `medium` and `deep`. Lens name: `tests`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

New or changed behavior without tests, tests that assert nothing real, broken or stale tests. The fix action is to write tests, per the run's `tests` mode.

How to work: list the behaviors the diff adds or changes (each branch of a new condition, each new public method, each acceptance criterion). For each, look for a test that would fail if the behavior broke. Read the existing tests of touched code: a test that only calls code without a meaningful assertion, or asserts what the change made untrue, counts.

- `rule_id`: `untested-behavior`, `empty-assertion` or `stale-test`; or the house rule when the digest has a testing rule that is broken.
- `category`: `tests`.
- `requirement_ref`: the `AC-n` the missing test would cover, when there is one.
- `evidence`: the `file:line` of the untested behavior (or the weak test) and the scenario a test should pin down.
- `suggested_fix`: the test to add or change: class, location (following the project's test style and layout), and what it asserts.

## Must NOT report

- Coverage for trivial code (accessors, plain data holders, one-line delegation).
- Coverage percentages.
