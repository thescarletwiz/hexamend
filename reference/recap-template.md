# Recap template

In `interactive` and `hybrid` the main agent renders this after the analysis phase as its message text, the whole recap: the file alone reaches nobody. No `recap.md` exists before that message; the printed text is saved as `recap.md` in the run's state folder at Go. In `autonomous` the recap is not printed: it is saved as `recap.md`, and the final report quotes it verbatim under `## Recap`. Fill every `{{REQUIRED: name}}` slot. Include an `{{OPTIONAL: name | condition}}` line only when its condition holds; otherwise omit the whole line. Slots are replaced by plain text; never leave a `{{...}}` in the output. Keep it to about 15 `key: value` lines, one line per key.

## Template

```text
hexamend · {{REQUIRED: branch}} · {{REQUIRED: level}} · {{REQUIRED: autonomy}}
requirements: {{REQUIRED: requirements}}
project: {{REQUIRED: project}}
baseline: {{REQUIRED: baseline}}
scope: {{REQUIRED: scope}}
related-scope: {{REQUIRED: related-scope}}
lenses: {{REQUIRED: lenses}}
extra lenses: {{OPTIONAL: extra-lenses | an extra lens was requested}}
house rules: {{REQUIRED: house-rules}}
rule conflicts: {{OPTIONAL: rule-conflicts | house-rules files disagree}}
config: {{OPTIONAL: config | a config file was read}}
notes: {{OPTIONAL: notes | the invocation carried free-text notes}}
tests: {{REQUIRED: tests}}
max-cycles: {{REQUIRED: max-cycles}}
retries: {{REQUIRED: retries}}
subagents: {{REQUIRED: subagents}}
assumptions: {{OPTIONAL: assumptions | a non-trivial assumption was made}}
open risks: {{OPTIONAL: open-risks | a contradiction, a red baseline or no gate exists}}
```

## Slot rules

- `branch`, `level`, `autonomy`: the resolved values (for a non-git `whole` run, the folder name instead of a branch).
- `requirements`: source and provenance (for example `Jira TRD-7 (fetched)`, `file docs/req.md`, `inferred from branch + commits`), then 3-5 acceptance criteria as `AC-1 …; AC-2 …`, shortened to one line.
- `project`: language and framework, and the gate commands found (test, lint, build, typecheck); if none: `none found, verification weaker`.
- `baseline`: result of the gates before any edit, for example `tests green (141), lint green` or `tests red (3 failing, pre-existing)`.
- `scope`: base branch, merge-base, number of files, and `whole` if the whole of the given paths is reviewed instead of the diff.
- `related-scope`: `report` or `fix-needed` (or `fix-all` when the user opted in).
- `lenses`: the built-in lenses active at this level. `extra lenses`: the extra lenses, by name.
- `house-rules`: the rule files used, native ones first, then foreign ones from other tools.
- `rule-conflicts`: which files disagree and which one wins.
- `config`: the config file used and which keys came from it; an invocation-only key it sets (`max-cycles`, `retries`, `related-scope`, `extra-lens`) is named as ignored.
- `tests`: `report`, `cover-fixes` or `full`. `max-cycles` counts the final review-only cycle. `retries` applies to test failures only.
- `subagents`: the evidence that subagents work, `yes (tool <name>)`; or, when the check failed, exactly `no (probe failed: <error>) · degraded: no subagents` (both parts, in this order, even when no spawn tool exists to probe with: the error is then that no spawn tool is available); then, after a downgrade, ` · level downgraded deep → medium` at its end.
- `assumptions`: each non-trivial assumption with its evidence, separated by `;`.
- `open risks`: contradictions between requirements, a red baseline, and `verification weaker` only when no gate was found (scout `gates none` or `baseline absent`).

## After printing

- From the analysis: an analyst question or `Contradiction:`/`Gap:` item goes into the prompt only in `interactive`/`hybrid` and only if all three hold: (a) the answer changes what gets built or fixed; (b) it cannot be inferred from requirements, code, rules, config, settings or git history; (c) a wrong guess would invalidate a large part of the run. Otherwise log its `conservative reading:` as an assumption (in `autonomous` also as an open risk).
- On Go, each answer to a `Contradiction:`/`Gap:` item is also written into `analysis/requirements.md`: on that item's line, `developer answer: <answer>` replaces `conservative reading: …`. Lenses, triage and fixers get that record, not `analysis.md`, so only there does the answer bind them.
- Provenance `tracker KEY (from branch name, unconfirmed)` → `requirements: <tracker> KEY (from branch name), confirm?`; `autonomous` uses it and logs an assumption. Provenance `none yet` → the analyst's menu goes into the prompt, and the answer relaunches the analyst (`infer` for option d).
- Scout `baseline red n` → open risk; the failures count as pre-existing; only `interactive` asks whether to continue.
- `interactive` and `hybrid`: ask one structured question with the options Go, Edit a value, Stop. In the same prompt put the analysis questions, the red-baseline question (interactive only), and, for `deep` without subagents, the question "downgrade to medium? (recommended)" word for word. Use the host's question tool if it has one, otherwise numbered options in text. An answer that accepts the downgrade ("downgrade", "yes", "medium") is a Go at `medium`: switch the level's knobs, append ` · level downgraded deep → medium` to `subagents` in `recap.md`, and start the cycle without printing the recap or asking again.
- `autonomous`: save the recap as `recap.md` without printing it, then continue; the report's `## Recap` carries it to the developer. If `deep` runs without subagents, downgrade to `medium` and append ` · level downgraded deep → medium` to `subagents`.
- After the recap, `hybrid` and `autonomous` ask nothing, except about a failed revert in `hybrid`.
