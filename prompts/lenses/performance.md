# Lens: performance

Runs at `deep`. Lens name: `performance`.

First read `lens-common.md` in the parent folder of this file (`prompts/lens-common.md` in the skill dir) and follow it: inputs, read-only rules, output schema and return line all come from there. Read it on its own, before you run anything else: its git rules (the `GIT_OPTIONAL_LOCKS=0` prefix, and `-c diff.autoRefreshIndex=false` on every `git diff`) apply from your very first git command.

## Finds

Clear algorithmic or I/O problems: N+1 queries or calls, unbounded loads, needless sequential work on hot paths.

How to work: look for loops that call a repository, client or remote service per element, especially when a batch method already exists; queries or reads with no limit on data that grows; quadratic work on collections that grow with users or data; independent slow calls made one after the other on a request path.

- `rule_id`: a short slug (`n-plus-one`, `unbounded-load`, `quadratic`, `sequential-io`).
- `category`: `performance`.
- `evidence`: `file:line`, what grows, and the cost (e.g. one query per sensor; the batch method at its `file:line`).
- `severity`: a per-element call or query where a batch method exists, an unbounded load or quadratic work on growing data is at least `medium`: its cost grows with the input, even when today's data or an in-memory test makes it look cheap. `low` is not a performance severity; a gain too small for `medium` is a micro-optimization, so leave it out.

## Must NOT report

- Micro-optimizations.
- Caching with no hot-path evidence.
