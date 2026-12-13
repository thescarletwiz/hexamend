# Levels

Level x knob table. Default level: `medium`.

| Knob | light | medium (default) | deep |
|---|---|---|---|
| Built-in lenses | requirements, correctness, house-rules | + maintainability, tests, security, regression, doc-drift | + edge-cases, performance, architecture |
| Extra lenses | run | run | run |
| Context depth | diff + touched files | + direct callers/callees, existing tests of touched code | + whole module, related tests, read-only `git log` of touched files, public API/contracts/migrations |
| Fix threshold (confidence, severity) | ≥85, high/critical only; exception: house-rule violations with confidence ≥85 at any severity | ≥75, medium and up | ≥65; low only for a clear readability gain or a house-rule violation |
| Clean Code smell tier fixed | none (correctness/requirements/house rules only) | objective; semi-objective with evidence | + subjective, only with concrete gain |
| Over-engineering | filter on fixes; diff-introduced OE not detected (no maintainability lens) | filter + remove diff-introduced OE (maintainability charter) | + architecture lens |
| Structural fix on untested code | skipped | skipped | tests first (if `tests≠report`), then fix |
| max-cycles (last one review-only) | 3 | 6 | 9 |
| retries (test failures only) | 1 | 2 | 3 |
| tests | report | cover-fixes | full |
| related-scope | report | fix-needed | fix-needed |
| Re-review, cycle 2+ | touched files + direct callers, lenses relevant to the changes | same | touched + callers; full portion with all lenses in cycle 1 and on the final code |
| Model tier | fast for collector and context-scout; strongest for the resolver; default for the rest | same | same + strongest for correctness + security lenses |
| Final report rendered by | report-writer subagent | report-writer subagent | report-writer subagent |

R-codes (R1-R8) are the rejection tests defined in prompts/triage.md.

The rules never change by level. Levels shift only the confidence bar and the active lenses.

## Lenses and levels

| Lens | Level | Finds | Must NOT report |
|---|---|---|---|
| requirements | all | unmet, partial or contradicted acceptance criteria. Silence in the spec is judged by reasonable-user expectation | scope creep as a bug (architecture/OE's job), unrelated improvements |
| correctness | all | logic errors, wrong conditions, null/off-by-one, races, wrong API use, broken control flow; each with a concrete failure scenario | hypotheticals without a scenario, style |
| house-rules | all | violations of the digest, citing the exact rule + source file | unwritten rules, rules explicitly silenced in code, tool/agent-behavior instructions |
| maintainability | medium+ | unclear naming, long/nested functions, duplication, dead code, ad-hoc branches in unrelated flows, logic in the wrong layer, files pushed past a size threshold; **speculative abstraction/config/flags introduced by the diff (R1, R4)**; comments that restate code, stale comments, commented-out code introduced by the diff | restructuring beyond the diff; rename-only nits that don't aid understanding |
| tests | medium+ | new/changed behavior without tests, tests that assert nothing real, broken/stale tests. Fix action = write tests per `tests` mode | coverage for trivial code, coverage percentages |
| security (basic) | medium+ | injection, authn/authz gaps, secrets, unsafe deserialization/input handling in changed code | generic hardening advice, risks with no reachable path |
| regression | medium+ | existing behavior the change breaks: callers of modified functions, changed signatures/return shapes, removed behavior, config/schema changes, tests that should have been updated. **Receives gate results; never runs tests itself** | requirement-driven changes, problems that predate the change |
| doc-drift | medium+ | a documented method/type/interface touched by the diff whose doc (Javadoc etc.) is now stale (params, return, behavior, exceptions). Fix = update the doc | missing docs on internal code (docs are expected only on public/reused surface) |
| edge-cases | deep | missing handling of empty/boundary/failure inputs, swallowed errors, bad fallbacks | unrealistic inputs; defensive noise ruled out by types/requirements (R7) |
| performance | deep | clear algorithmic/I/O problems (N+1, unbounded loads, needless sequential work on hot paths) | micro-optimizations, caching with no hot-path evidence |
| architecture / over-engineering | deep (as lens; it is a filter at all levels) | unnecessary abstractions, wrappers, flags, speculative generality, layer leaks introduced by the diff, over-built fixes | restructuring beyond the diff |
