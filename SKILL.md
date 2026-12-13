---
name: hexamend
description: Use when an implemented branch, package or set of files should be reviewed against its requirements and fixed until nothing worth fixing is left. Edits the working tree only; never runs git. Only when the user explicitly names hexamend; it edits the working tree over many cycles.
disable-model-invocation: true
argument-hint: "[light|medium|deep] [interactive|hybrid|autonomous] [req=<file|key|URL>] [scope=<path|package|ref>…] [whole] [key=value…] | init | update-config | resume[=<run-id>]"
metadata: {opencode/autoinvoke: "false", opencode/slash: "true"}
---

# hexamend

## Overview

Subagents read, review and fix; you keep state under `state/<run-id>/`.

- Never a git write. Git runs in its own Bash call, never tacked onto other work, never a silent probe; listing or finding files uses `find`, not git. `export GIT_OPTIONAL_LOCKS=0;` first, no `-c` instead; `git diff` always as `git -c diff.autoRefreshIndex=false diff`.
- Never read source code, `prompts/` or `reference/clean-code/`, except in degraded mode.
- Read on demand: `reference/levels.md`, `reference/autonomy.md`.

## Arguments

Parse the parameters from the invocation message (the text after the skill name, or an `ARGUMENTS:` line).

- Bare words: level `light`/`medium`/`deep`; autonomy `interactive`/`hybrid`/`autonomous`; `whole`; sub-commands `init`, `update-config`, `resume[=<run-id>]`.
- `key=value`: `req=`, `scope=`, `rules=` and `extra-lens=` (repeatable; `extra-lens` also comma-separated), `base=`, `related-scope=` (`report`/`fix-needed`/`fix-all`), `notes=`, `tests=` (`report`/`cover-fixes`/`full`), `max-cycles=` (integer ≥ 1, cap cycle included), `retries=` (integer ≥ 0), and any key of `reference/config-template.md`.
- Natural language becomes notes unless it clearly names a parameter.
- An unknown bare word or disallowed value: stop, name it, list valid values, write nothing.
- Precedence: explicit argument > `.hexamend/config.md` > auto-discovery > level default. Defaults: `medium`, `hybrid`.
- `max-cycles`, `retries`, `related-scope`, `extra-lens` are invocation-only: ignored in the config, noted on the recap.

## Phase 0: Setup

1. Resolve this skill's absolute directory once (none given: `~/.agents/skills/hexamend/`); pass its paths absolute.
2. Read `.hexamend/config.md`, if any (keys, notes); write nothing yet.
3. **Subagent check.** Look in your tools for a "Spawn tool names" tool (`reference/hosts.md`). Found → subagents: yes (tool `<name>`). Not found → launch one trivial subagent; only an actual failure gives subagents: no (probe failed: <error>) and degraded mode.
4. `init` / `update-config`: follow `init.md`. `resume`: go to Resume.

## Phase 1: Analysis

### Validation

Read-only git queries, in order; the first failure stops with its message, creating nothing, `.hexamend/` included.

1. **Repository**: `git rev-parse --show-toplevel`. Not a repository and no `scope=… whole` → stop with exactly: "not a git repository: use `scope=<path> whole`; full non-git support is planned for v1.1". With it → non-git mode (no base, no diff): go to step 4.
2. **Base**: `base=`, else the config's `base`/`base-branches` for the branch kind, else `main` for `hotfix/*`, else `develop`. If the default is missing, or the branch name or upstream suggests another base, take the existing candidate with the smallest `git -c diff.autoRefreshIndex=false diff --shortstat` to its merge-base; state it in the recap. `git rev-parse --verify <base>` and `git merge-base HEAD <base>` must succeed; if not, in diff mode stop: "base `<base>` not found or has no merge-base with HEAD; pass `base=<branch>`"; with `whole`, note it in the recap and go on without a diff.
3. **Diff manifest**: `git -c diff.autoRefreshIndex=false diff --name-only <merge-base> -- . ':(exclude).hexamend'` plus `git ls-files --others --exclude-standard` (minus `.hexamend/`). Empty without `whole` → stop: "empty diff: `<branch>` has no changes against `<base>`; nothing to review (use `scope=<path> whole` for existing code)".
4. **Scope tokens**, each resolved in order: existing file/dir/glob → git ref → namespace/package (directory match or declaring files). No match → stop naming it. Several → the first, asked about (`interactive`/`hybrid`) or stated (`autonomous`) in the recap. Scope manifest = the diff manifest narrowed to the tokens, or with `whole` every file under them.
5. **Rules and extra lenses**: every `rules=` and config-listed file must exist. An extra-lens skill name resolves in order `.agents/skills`, `~/.agents/skills`, `.claude/skills`, `~/.claude/skills`, your own skills directory, explicit path; quoted text as is. Not found → stop naming it.

Run-id = `YYYYMMDD-HHMM-<slug>`, slug = branch name lowercased, each run of characters outside `[a-z0-9]` → one `-` (non-git: the scope folder's name). Create `.hexamend/state/<run-id>/`; if `.hexamend/.gitignore` is missing, write `*` (with `share-config: true`: `*`, `!.gitignore`, `!config.md`, one per line). Write `params.md`: each parameter with its origin (argument, config, inferred, default), skill dir, subagent result, base, merge-base, scope manifest, then an empty `## answers`.

### Analysts

With a merge-base, first write the **diff file** `analysis/diff.txt`: `export GIT_OPTIONAL_LOCKS=0; { git -c diff.autoRefreshIndex=false diff <merge-base> -- . ':(exclude).hexamend'; git ls-files --others --exclude-standard -- . ':(exclude).hexamend' | sed 's/^/untracked: /'; } > <file>`. Launch both together:
- `analyst-requirements`: requirements source(s), or the literal `none` without `req=`, autonomy, branch, base, merge-base, `branch-pattern`, visible tracker tools (names matching `jira|atlassian|trello`), diff manifest, diff file, notes → `analysis/requirements.md`.
- `context-scout`: scope manifest, config path, `rules=`, inline gate commands → `analysis/house-rules-digest.md`, `analysis/profile.md`, `gates-baseline.md`.

Relaunch a `failed` return once; failing again stops the run.

Write `analysis.md`: both return lines; when `q>0`, the `questions:` sections (print only them); the requirements record's `Contradiction:`/`Gap:` lines with their `conservative reading:`; your assumptions; open risks. For the recap you may read `AC-` lines, `profile.md`, `gates-baseline.md`, the digest's sources and `conflicts:`.

## Phase 2: Recap

`interactive`/`hybrid`: print the whole recap (`reference/recap-template.md`) as message text: a heredoc, file or `cat` output reaches nobody and is not "above"; no `recap.md` before it. Then follow its "After printing" (end with its prompt, wait). `autonomous`: save as `recap.md` only; the report quotes it verbatim.

- **Go**: save as `recap.md`; record answers in `analysis.md`, `params.md` and `analysis/requirements.md` (template); then Phase 3.
- **Edit a value**: apply it, redo only what it affects (validation for base/scope, else the matching analyst), re-render, ask again.
- **Stop**: delete `state/<run-id>/`, end.

## Phase 3: Cycle

In cycle k, `<c>` = `state/<run-id>/cycle-<k>/`. Cycle `max-cycles` is the **cap cycle**: steps 1-3 and 10 only. *Test inputs*: tests mode, `test-touched-cmd` unexpanded, baseline-red tests.

1. **Review.** With a merge-base, rewrite the diff file as `<c>/diff.txt`. In one message, every active lens (role `lenses/<name>`, `reference/levels.md`) and extra lens (`prompts/extra-lens-wrapper.md`, named `extra-<n>`, with its text or path), given level, cycle, scope mode, base, merge-base, scope manifest, diff file, `related-scope`, requirements record and notes; from cycle 2 also the ledger, previous changed-files list, re-review scope and frozen spots; output `<c>/findings-<lens>.jsonl`. Regression also gets `cycle-<k-1>/gates.md` (cycle 1: `gates-baseline.md`).
   - Re-review from cycle 2: previous changed files plus direct callers; lenses requirements, correctness, house-rules, the previous summary's `lenses:`, regression (medium, deep), extra lenses. Deep: the cap cycle and Loop control's cycle k+1 review the full portion with all lenses.
2. **Collect.** One collector: `<c>/findings-*.jsonl`, ledger, previous changed-files list, scope mode (`diff`/`whole`/`non-git-whole`), `related-scope`, output `<c>/collected.jsonl`; pass no id.
3. **Triage.** Print `id route file fingerprint` of `triage` and resolver records (`python3 -c`). Batch the `triage` ones by file, 5-8 each; all triages in one message: ids in `collected.jsonl`, requirements record, run parameters, ledger (excerpt: the batch's files), output `<c>/triage-<b>.md`. Malformed rows → relaunch that batch once. Upsert each triage row (never an `outside` or dropped record) with `fingerprint`, `cycle` and a status: `skip` → `skipped`, `defer-to-developer` → `needs you`, `already-fixed` as is, `fix` none yet. Never overrule triage.
   - Cap cycle: each `fix` row and resolver record → `needs you`, "cycle cap reached"; go to step 10.
4. **Route.** `defer-to-developer` rows (id, files, tags) go into `parked.md`. A fix whose `files` overlap such a row's is **held** there. Frozen-spot records (same `file + symbol`) → `needs you`, the freeze's reason; no fixer or resolver.
5. **Plan.** A fix or resolver record whose files overlap another's, or that touches an always-serialized file (lockfiles, build/config files, DI wiring, index/barrel files, migrations, shared base classes/types), joins the **sequential group**: one per message, each through step 9 before the next. The rest run first, in **parallel batches** on disjoint files of at most 4 fixers (or the `reference/hosts.md` limit).
6. **Fix.** Per batch or sequential item (batch id `p<n>` or `s-<id>`):
   - `sh <abs skill dir>/scripts/manifest.sh <c>/manifest-<batch>-before.txt <scope and allowed files>`.
   - Before each attempt, `sh <abs skill dir>/scripts/snapshot.sh .hexamend/state/<run-id> <id> <allowed files, written out>` (`snapshots/<id>/`; first touch: `snapshots/original/`).
   - Upsert `in-flight`; launch the **fixer**: cycle, fix id, its record and triage row (`<c>/collected.jsonl`, `<c>/triage-<b>.md`), requirements record, scope boundary, `Allowed files:` on one line (triage `files`, declared related files, and under `cover-fixes`/`full` the conventional test files), test inputs, `snapshots/<id>/`, retry context, output `<c>/fix-<id>.md`.
   - **Resolver**: route, record, the attributed fix and the earlier finding (ledger row with the record's fingerprint), their ledger entries and fix reports, `snapshots/`, allowed files = both fixes' `files`, requirements record, test inputs, pre-attempt snapshot `snapshots/<id>/`, output `<c>/resolve-<id>.md`.
7. **Checks**, after each sequential item, once per parallel batch: `sh <abs skill dir>/scripts/manifest.sh <c>/manifest-<batch>-after.txt <same files>`; a changed or new file no return line declares is an undeclared write. One **fix-check**: batch id, records, triage rows, end-batch choice, per fix allowed files, snapshot folder and fix report, tests mode, output `<c>/fixcheck-<batch>.md` (none for a resolve with files `-`).
8. **Gates.** Run each fix report's `tests:` command, check mode, into `<c>/`; read only exit status and failing tests. Red parallel batch → revert, redo as a sequential group (no retry counted).
9. **Outcomes**, upserted as known:
   - `done` (files `-` → `already-fixed`), `ok`, green → `fixed` (`fixed*` if `inferred`) with `fix_summary` and `files` as `{path, sha256_after}`.
   - `failed` "finding no longer present" → `already-fixed`; no retry, no restore.
   - Invasive or undeclared write → revert, retry once with a fresh fixer given the violation; again → `skipped`, "fix too invasive".
   - Red tests, or poor output (crash, empty, misses the finding) → revert, retry with a fresh fixer given the failure, up to `retries`; then revert, `failed`.
   - `blocked` → allowed files must equal `snapshots/<id>/` (else revert); re-queue after the sequential group (this cycle or next).
   - Resolver `resolved`: files `-` → the record `already-fixed`; else checks and gates pass → `fixed`, if not revert: `failed` (no retry). `failed`: with `attribution: missing` → the record `needs you`, "no earlier fix to attribute", revert nothing; `resolver-oscillation` → the spot stays as after the earlier fix, frozen (`file + symbol`, `parked.md`), the record and the attributed fix's finding `needs you`, `conflicting`; `resolver-regression` (any reason) → revert the attributed fix by **Revert**: its finding `failed`, "regression of F<n>; reverted" (F<n>: the earlier finding, else the record), the record `already-fixed` (not restored: the record, its finding and F<n> `needs you`, Revert's reason).
   - **Revert**: (1) a later fix touched these files → restore nothing, freeze the spot; `needs you`, "revert blocked by later fix F<n>" (not `conflicting`). (2) `sh <abs skill dir>/scripts/snapshot.sh -r .hexamend/state/<run-id> <id> <files, written out>` restores only run-written states (trail, snapshot); each `EDITED <file>` is treated as a developer edit and kept; the fix `needs you`, "developer edit in <file>; not restored"; EDITED or any failure: not clean. (3) Gates must equal the pre-fix result, else not clean. Not clean → `interactive`/`hybrid` stop and ask; `autonomous` checkpoints, ends ABORTED (resumable).
   - **Checkpoint** before each batch's `in-flight` upsert, in that command: `sh <abs skill dir>/scripts/checkpoint.sh .hexamend/state/<run-id> cycle=<k> phase=<batch>`.
10. **Checkpoint.** Full fast suite (`gates-baseline.md` gates, check mode) into `<c>/gates.md`; no edit → copy the previous. Write the **changed-files list** `<c>/changed-files.txt` (this cycle's changes), then `checkpoint.sh` with `cycle=<k> phase=checkpoint`, even without edits. Then `cycle-<k>-summary.md`, ≤ 15 lines: returns per role, outcome per fix, gates, `lenses:` (`contributing_lenses` of this cycle's fixed findings, by `python3 -c`), `worthwhile: yes|no`, subagents launched.

## Loop control

**Worthwhile**: triage decided `fix` or `defer-to-developer`, or a resolver route. A cycle with none is a **confirming pass**. After each checkpoint:

- k = `max-cycles`, or a confirming pass → stop cycling; but at deep, a confirming pass before the cap triggers one full-portion all-lens cycle k+1 (fixes allowed, except as cap cycle), unless one already reviewed the current code (its and later `changed-files.txt` empty).
- Otherwise → cycle k+1. If every remaining fix is held: `interactive` asks parked items now; `hybrid` goes on.

After the last cycle: held fixes → `needs you`, "depends on parked F<n>"; still `blocked` → `failed`, "blocked: needed files outside its plan"; end batch; full fast suite into `gates-end.md` (or copy the last `gates.md`).

End state, from `gates-end.md` and ledger counts:
- **CLEAN**: last cycle a confirming pass, every baseline-green gate green, no `needs you`, `failed` or `in-flight` row.
- **ABORTED (resumable)**: unclean revert in `autonomous`, or interrupted.
- **DONE WITH OPEN ITEMS**: otherwise.

## End batch (interactive)

Only with parked items or `needs you`/`failed` rows: follow "End batch" in `reference/autonomy.md`.

## Report and cleanup

Launch the report-writer: state folder, run-id, report path `.hexamend/reports/<run-id>.md`, end state, run facts: branch or folder, level, autonomy, cycles run and cap, subagents per cycle, tokens if reported, inferred config keys (`params.md`), end batch shown, interactive +1 cycle run, degraded mode. Set `end_state` by `checkpoint.sh`. On CLEAN only, delete `state/<run-id>/`. Your final message: the writer's return, verbatim (never reworded or summarised) and alone.

## Resume

Target: `resume=<run-id>`, else the latest state folder whose `checkpoint.json` `end_state` is ABORTED (resumable) or absent. Never resume DONE WITH OPEN ITEMS: say so, stop.

1. Read `params.md`, `recap.md`, `checkpoint.json`, `reference/hosts.md` (tiers); skip validation, analysis, recap wait.
2. Re-hash checkpoint `hashes` paths (mismatch whose hash its fix's trail lacks: edited meanwhile; keep it). Before any other command, diff or ledger write, send as its own message (no wait) `hexamend resume · <run-id> · <level> · <autonomy> · cycle <checkpoint cycle>` / `kept: <n> fixes · rolled back: <ids|none> · edited meanwhile: <files|none>` (rolled back: unedited `in-flight` rows).
3. Revert, re-queue `in-flight` rows; unclean: Revert's stop (`autonomous`: checkpoint, ABORTED); keep `fixed`, `parked.md`.
4. Continue at checkpoint `cycle`/`phase`, spawns on Delegation template tiers.

## State

- **Checkpoint** `checkpoint.json`: written only by `sh <abs skill dir>/scripts/checkpoint.sh <state> <key>=<value>…` (keys `cycle`, `phase`, `end_state`; it recomputes `hashes`), never by hand, `sed` or `python3`.
- **Ledger** `ledger.jsonl`, one row per finding `id`: change it only with this upsert; otherwise only a `python3 -c` printing status counts or named fields of named ids; never read or print rows.

  ```
  python3 -c 'import json,os,sys
  p=sys.argv[1];new=json.load(sys.stdin)
  K="id,fingerprint,decision,status,reason,fix_summary,files,cycle,inferred,tags".split(",")
  S=["in-flight","fixed","fixed*","skipped","failed","needs you","already-fixed"]
  assert set(new)<=set(K)and new.get("status","in-flight")in S,(K,S)
  open(p,"a").close(); rows=[json.loads(l) for l in open(p) if l.strip()]
  old=[r for r in rows if r.get("id")==new["id"]]
  old[0].update(new) if old else rows.append(new)
  open(p+"~","w").write("".join(json.dumps(r)+"\n" for r in rows));os.replace(p+"~",p)' <state>/ledger.jsonl <<'ROW'
  <json-row>
  ROW
  ```

## Delegation template

Launch an isolated subagent: "You are a hexamend subagent. First read `<abs skill dir>/prompts/<role>.md` (no other command beside it); follow it exactly. Skill dir: `<abs>`. Repository root: `<abs>`. Inputs: `<every input listed here, absolute paths>`. House rules: then read `<abs state>/analysis/house-rules-digest.md` and obey it (`not built yet` before the scout ran). Write `<abs output path(s)>`. Return only your role file's return line. Git: only reads your role file allows, `export GIT_OPTIONAL_LOCKS=0;` before a command's first git call, `diff` with `-c diff.autoRefreshIndex=false`. No subagents." The return is the reply's last line; ignore text before it. Use a generic edit-capable agent, not Explore/Plan. Name the tier's model in every spawn (`reference/hosts.md`; omit only where the host cannot choose): fast for collector and context-scout; strongest for the resolver and, at deep, the correctness and security lenses; default for the rest, analysts included.

**Degraded mode** (subagents: no): run each role inline from its role file, still writing its output; keep only its return line. Where subagents are read-only (`reference/hosts.md`), only fixer and resolver run inline.

## Red flags

Stop if you catch yourself:
- opening source, a role file or a Clean Code table, even into `/dev/null`;
- scheduling a wake-up, timer or poll instead of awaiting subagents;
- launching a fixer or resolver in the cap or interactive +1 cycle, or a fixer on an always-serialized file beside another fixer;
- asking anything in `autonomous`, or after the recap in `hybrid`;
- writing helper scripts or scratch files outside `state/<run-id>/` (`/tmp` included);
- offering a commit, stage or branch, even after the report.
