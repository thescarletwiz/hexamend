# Report template

The report-writer renders two outputs from the run's state folder: the chat report (printed to the user) and the saved report file `.hexamend/reports/<run-id>.md` (chat report plus the file additions below). Fill every `{{REQUIRED: name}}` slot. Include an `{{OPTIONAL: name | condition}}` item only when its condition holds. Slots are replaced by plain text; never leave a `{{...}}` in the output. Sections with no content (for example no open items on a CLEAN run) may be omitted; the sections present keep the order below. Before returning, check your output against "Checks" at the end.

The run-id is `YYYYMMDD-HHMM-<slug>`: the run's start date and time, then the branch name lowercased with every run of characters outside `[a-z0-9]` replaced by a single `-` (for a non-git `whole` run, the scope folder's name, same rule). It is also the name of the run's state folder, and the report file is `.hexamend/reports/<run-id>.md`.

## Status mapping

| Triage decision | Fixer / later outcome | Report status |
|---|---|---|
| `fix` | `done`, checks + gates pass | `fixed` (`fixed*` if `inferred`) |
| `fix` | fix-check still invasive after 1 retry | `skipped`, reason "fix too invasive" |
| `fix` | tests red / poor output after `retries` | `failed` (reverted; listed under Needs you) |
| `fix` | regression, resolver failed | `failed`, reason "regression of F-n; reverted" |
| `fix` | revert needed but a later fix touched the same files | `needs you`, reason "revert blocked by later fix F-n" |
| `fix` | revert needed but the file does not match what the run last wrote | `needs you`, reason "developer edit in <file>; not restored" |
| `fix` | held (files overlap a parked item) until run end | `needs you`, reason "depends on parked F-n" |
| `fix` | `blocked` (internal only) | re-queued; if still blocked at run end → `failed`, reason "blocked: needed files outside its plan" |
| `fix` | spot frozen by oscillation | `needs you`, reason `conflicting` |
| `fix` | worthwhile in the review-only cap cycle (incl. regressions/oscillations) | `needs you`, reason "cycle cap reached" |
| `fix` | worthwhile in the interactive +1 cycle (review-only) | `needs you`, reason "found after your answers" |
| `skip` | — | `skipped` (reason mandatory, R-n when applicable) |
| `already-fixed` | — | `already-fixed` |
| `defer-to-developer` (interactive: `design-change`, `high-impact`) | answered in end batch → fixed/skipped; unanswered → `needs you` | per answer |
| `defer-to-developer` (hybrid: `high-impact` only) | not applied | `needs you` |
| `fix` / `skip` with `inferred=true` (hybrid `design-change`; autonomous all) | as for `fix` / `skip` | `fixed*` / `skipped`; autonomous `high-impact` also in the high-impact list |
| (no triage) | pre-existing code / outside scope / related-code report-only | not in this table → "Noticed outside scope" |

`outside scope, required` appears in the Reason column for related-code edits under `fix-needed`.

## Chat report

Top block, in this order: header; end state with cycles (and cap) and counts per status; gates line; requirements and how many are met; the two guarantee sentences.

Sections, in this order: (autonomous only) High-impact inferred decisions, Needs you, Findings, Decided for you, Noticed outside scope (not touched), the `Cycles:` line, the `Full report:` line.

Findings table columns: ID · Lens (all contributing lenses) · Sev · Where · Finding · Decision · Reason / what was done. A `*` marks a fix made by inference (`fixed*`; there is no `skipped*`). Confidence appears only in the file. Decision cells use only the report statuses: `fixed`, `fixed*`, `skipped`, `failed`, `needs you`, `already-fixed`.

Row order: open (needs you, failed) first, then fixed, then skipped and already-fixed; severity descending within each group. Over 30 rows, open and fixed rows are shown in full and skipped and already-fixed rows fold into counts per reason; the file always has every row.

Needs you also lists any gate that was green at baseline and is red now.

Guarantee sentences (verbatim; each may carry ` (<gates run>)` before the final period):
- "No test passing at baseline fails now, among the gates run." Omit it when a baseline-green gate is red; that gate then appears under Needs you.
- "No known bug above threshold left unresolved or unreported, among the gates run." Always present.

### Chat skeleton

```text
## hexamend · {{REQUIRED: branch}} · {{REQUIRED: level}} · {{REQUIRED: autonomy}}
{{REQUIRED: end-state}} · {{REQUIRED: cycles}} (cap {{REQUIRED: cap}}) · {{REQUIRED: status-counts}}
{{OPTIONAL: degraded-line | the run had no subagents: "degraded: no subagents"}}
{{OPTIONAL: plus-one-line | an interactive +1 cycle ran: "+1 cycle after your answers (outside cap)"}}
Tests: {{REQUIRED: tests-gate}}{{OPTIONAL: lint-gate | a lint gate was run: " · Lint: <result>"}} · Files changed: {{REQUIRED: files-changed}}
Requirements: {{REQUIRED: requirements}}
{{OPTIONAL: guarantee-1 | no baseline-green gate is red}}
{{REQUIRED: guarantee-2}}

### High-impact inferred decisions ({{REQUIRED: n}})
{{REQUIRED: high-impact-list}}

### Needs you ({{REQUIRED: n}})
{{REQUIRED: needs-you-list}}

### Findings
{{REQUIRED: findings-table}}
{{OPTIONAL: inference-footnote | a Decision cell carries `*`: "(* = decided by inference, see "Decided for you")"}}

### Decided for you ({{REQUIRED: n}})
{{REQUIRED: decided-list}}

### Noticed outside scope (not touched) ({{REQUIRED: n}})
{{REQUIRED: outside-list}}

Cycles: {{REQUIRED: cycles-line}}
{{OPTIONAL: save-config-line | hybrid or autonomous, or interactive with no end batch: "Save inferred config: run `/hexamend init` (<keys> were inferred)."}}
Full report: {{REQUIRED: report-path}}
```

Slot notes:

- `cycles`: `1 cycle` for one cycle, otherwise `<n> cycles`.
- `status-counts`: `<n> <status>` per status with a non-zero count, joined by ` · `.
- `lint-gate`: when no lint gate ran, the whole ` · Lint: …` part is left out, separator included.
- Optional sections, each kept or dropped whole with its heading: High-impact inferred decisions (autonomous mode, at least one high-impact decision inferred); Needs you (at least one open item: finding, options, recommendation, "Not applied."); Decided for you (at least one inferred decision or assumption); Noticed outside scope (at least one item). A section that is kept always shows its count `(n)`; never leave an empty `()`.

When the end state is ABORTED, the header keeps line 1 and line 2 becomes `ABORTED (resumable) — resume with /hexamend resume=<run-id>` (no cycles/cap text needed); the file is written with the work done so far.

## Worked example

```text
## hexamend · feature/TRD-7 · medium · hybrid
DONE WITH OPEN ITEMS · 3 cycles (cap 6) · 9 fixed · 4 skipped · 1 failed · 1 needs you
Tests: green (baseline 141 → now 146, +5 new) · Lint: green · Files changed: 6 (+84 −31)
Requirements: Jira TRD-7, 4 items → all met
No test passing at baseline fails now, among the gates run (unit tests, lint).
No known bug above threshold left unresolved or unreported, among the gates run.

### Needs you (2)
- F7 high · TradeController returns amounts as strings; AC-2 needs numbers, a breaking HTTP contract change.
  Options: A) new versioned endpoint  B) change in place with a deprecation note. Recommended: A. Not applied.
- F11 med · rebate rounding test still red after 2 retries → reverted.

### Findings
| ID  | Lens              | Sev  | Where                   | Finding                          | Decision  | Reason / what was done             |
|-----|-------------------|------|-------------------------|----------------------------------|-----------|------------------------------------|
| F7  | requirements      | high | TradeController.java:12 | amounts returned as strings      | needs you | breaking public API (hybrid)       |
| F11 | tests             | med  | RebateTest.java:40      | rounding case untested           | failed    | test red after 2 retries; reverted |
| F1  | correctness+regr. | high | TradeService.java:88    | fee computed before rebate       | fixed     | reordered; test added              |
| F3  | security          | high | TradeController.java:51 | tradeId not checked against user | fixed     | ownership check + test             |
| F4  | house-rules       | med  | TradeAssembler.java:22  | logs the API key (CLAUDE.md#3)   | fixed     | key masked in the log line         |
| F6  | maintainability   | med  | FeeCalc.java:10-60      | 50-line method, 4 nested ifs     | fixed*    | split in 2; names from house rules |
| F5  | maintainability   | low  | TradeAssembler.java:40  | extract helper                   | skipped   | R6: helper would only restate code |
| F9  | maintainability   | low  | CreditPolicy.java:12    | sort fields alphabetically       | skipped   | R8: taste only, no concrete gain   |
(* = decided by inference, see "Decided for you")

### Decided for you (2)
- F6: split FeeCalc by phase, not by type — smaller diff, matches existing PriceCalc.
- Assumed "fee" in AC-3 includes partial fees (AC text + existing tests).

### Noticed outside scope (not touched) (1)
- GatewayClient.java:70 (from merged TRD-3): retries without a limit. Worth an issue.

Cycles: 1 → 11 found, 7 fixed · 2 → 4 found, 2 fixed · 3 → 0 (confirming pass)
Save inferred config: run `/hexamend init` (base, test command were inferred).
Full report: .hexamend/reports/20261022-1430-feature-trd-7.md
```

## Saved report file

The file is the chat report plus these additions, in this order after the chat report. Items 1-8 are headed sections; item 9 is a single line.

1. Recap: {{REQUIRED: recap-quote}} (the saved `recap.md`, quoted).
2. Every finding row, with an added Confidence column: {{REQUIRED: full-table}} (columns: ID · Lens · Sev · Where · Finding · Confidence · Decision · Reason / what was done).
3. Per-cycle detail: {{REQUIRED: cycle-detail}} (findings per lens, fixes, retries with causes, resolver outcomes).
4. Gates at baseline vs end: {{REQUIRED: gates-compare}} (including pre-existing failures).
5. Files changed with tier: {{REQUIRED: files-tier}} (`portion` or `outside scope, required`).
6. All three tiers of "Decided for you": {{REQUIRED: decided-tiers}} (high-impact decisions; design inferences with finding, options, choice, why, files; analysis assumptions with evidence; minor inferences, which appear in the file only and never in chat).
7. Residual risks: {{REQUIRED: residual-risks}} ("verification weaker" when there are no tests).
8. Notes: {{REQUIRED: notes}} (requirements provenance, house-rules conflicts, a branching-model recommendation if the repo does not follow one, a resume hint).
9. Cost line: {{REQUIRED: cost}}, rendered as the literal `Cost: subagents per cycle: <n1>, <n2>, …`; append token counts only if the host reports them.

## Checks

Before returning, verify the chat report: line 1 is `## hexamend · <branch> · <level> · <autonomy>`; line 2 starts with the end state and contains `cycle(s) (cap n)` (or, for ABORTED, the resume line); there is a `Tests:` line and a `Requirements:` line; guarantee sentence 2 is present, and sentence 1 too unless a baseline-green gate is red; the sections present are in the order above; every Decision cell is one of the six statuses; and, in the file, a Confidence column and a `Cost: subagents per cycle:` line exist.
