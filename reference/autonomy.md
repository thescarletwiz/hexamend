# Autonomy

## Modes

| | analysis questions | recap | design-change finding | breaking API / migration |
|---|---|---|---|---|
| `interactive` | yes | waits | parked → end batch | parked → end batch |
| `hybrid` (default) | yes | waits | decided conservatively (`fixed*` / `skipped`) | not applied → `needs you`; run ends DONE WITH OPEN ITEMS |
| `autonomous` | never | saved, not printed; the report quotes it under `## Recap`; continues | decided conservatively | decided conservatively; listed at the very top as "High-impact inferred decisions" |

## When to ask

| Situation | interactive | hybrid | autonomous |
|---|---|---|---|
| Inferable (names, style, obvious choice, base, rules, issue key) | infer + log | infer + log | infer + log |
| No requirements source / connector not ready | menu (analysis) | menu (analysis) | infer from code, provenance flagged |
| Contradictory/ambiguous requirement | ask (analysis) | ask (analysis) | most conservative reading → assumption + open risk |
| Ambiguous scope token | ask | ask | first match, stated in recap |
| Empty diff (default diff mode only; not with `whole`) / base unresolvable | stop with message | same | same |
| Non-git folder without `scope=… whole` | stop with message | same | same |
| No test/build command | continue, "verification weaker" | same | same |
| Red baseline tied to requirements | ask in recap prompt | continue, pre-existing failures reported | same as hybrid |
| Deep without subagents | ask "downgrade to medium? (recommended)" in recap | same | downgrade automatically, say so |
| Design-change finding | park, end batch | decide (conservative) | decide (conservative) |
| Breaking public API / data migration | park, end batch | park, report-only | decide, high-impact list |
| Security fix with one clear safe option | fix | fix | fix |
| Oscillation unresolved / failed after retries | listed in end batch | `needs you` / `failed` in report | same as hybrid |
| Revert not clean / nothing else can proceed | stop and ask | stop and ask | stop, save state, ABORTED (resumable) |

## Parking rule

**One parking rule**. A finding not inferable from requirements, code, house rules or notes is tagged `design-change`; a breaking public API change or data migration is additionally tagged `high-impact`. Triage then outputs `defer-to-developer` **only when the mode parks that tag** (Modes table above): interactive parks `design-change` and `high-impact`; hybrid parks `high-impact` only; autonomous parks nothing. In every other case triage decides itself: `fix` or `skip`, `inferred` per its Decisions section (conservative inference). A finding "depends on a parked item" when its `files` overlap the parked item's `files`.

## End batch

Only `interactive`, with parked items or `needs you`/`failed` rows; at most 4 questions per call. First, word for word even for a single item, "Apply all recommendations?" (yes / choose per item: a question each, 2-3 options and the recommendation). The recommended option does what the cited criterion's own words ask, and no more: a point the requirements record leaves open (where a value is stored or forwarded) goes into another option, never into the recommendation as a clause or a condition. Word the recommendation so no other option narrows it: "accepts the due date", not "records it" beside an option that stores it. Offer save-config (accept / edit / decline) only beside another question; else the report prints it. Unanswered items stay `needs you`. Apply the chosen fixes (steps 5-9 of the cycle), giving the fixer and fix-check the chosen option word for word with no condition added (no "report blocked if …") and, as out of scope, what each unchosen option adds, then those held on them. If any fix was applied, run **one +1 cycle** outside `max-cycles`, review-only like the cap cycle; its worthwhile findings → `needs you`, "found after your answers".
