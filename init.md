# init and update-config

Set up or change the project's `.hexamend/config.md`. Nothing is reviewed or fixed here, no subagent is needed, and the run never touches git except for read-only queries (`GIT_OPTIONAL_LOCKS=0 git ...`). The only files this flow may write are `.hexamend/config.md` and `.hexamend/.gitignore`, and only after the developer has confirmed (step 4). The one other write, to the project's own `.gitignore`, is the optional step 5.

Work from the project root (the git top level; outside git, the current folder).

## Modes

- `init`, no `.hexamend/config.md`: **create mode**. Detect everything, propose, write after confirmation.
- `init`, config exists (for example written by another agent): **update mode**. Never overwrite silently: the proposal is the **existing values**, pre-filled. Re-detected values are informational only: they are shown beside a differing existing value and applied only to a key the developer names. Change nothing until the developer confirms, then write only the named keys. Every other key line and the free-text Notes are kept exactly as they are.
- `update-config`, config exists: update mode, as above. Re-detect first, so values that no longer match the repo are flagged ("config says X, repo now shows Y") without being applied. `update-config key=value ...` given on the invocation names exactly those keys: show the existing values with those edits applied, validate them as in step 3, and after confirmation write those keys and nothing else (the share question is asked only if `share-config` is among them). A refused key (step 3) stays refused.
- `update-config`, no config: stop with "no `.hexamend/config.md` here; run `/hexamend init` first". Create nothing, not even `.hexamend/`.

## 1. Detect (read-only)

Every detected value gets an origin: `detected` (with the evidence, one short phrase), `existing` (update mode), or absent.

- **Ecosystem and gate commands**: marker files (build files, manifests, lockfiles). Commands in this order: house rules, manifests and build files, CI configuration. Fast local commands only (unit tests of touched code, lint, typecheck, build); never e2e or anything needing external services. Always check mode, never `--fix`, never a formatter that writes. A gate with no command found gets no key line.
- **Test location**: where the tests live and how they are named, from the rules and the existing files. It is shown to the developer and recorded in the Notes, not in a key.
- **Bases**: `base` is the first existing of `develop`, `main`, `master` (check with `GIT_OPTIONAL_LOCKS=0 git rev-parse --verify`). `base-branches` lists a base per branch kind only when the repo shows more than one (for example `feature` and `hotfix`).
- **Branch pattern**: a regular expression searched in the branch name whose **first capturing group is the issue key**. Use only syntax every regex flavour shares: groups, character classes, quantifiers, anchors, alternation; no named groups, no lookaround, no inline flags. Example: `^[a-z]+/([A-Z][A-Z0-9]*-[0-9]+)` turns `feature/PROJ-123-add-x` into `PROJ-123`. Derive it from the current and recent local branch names (`GIT_OPTIONAL_LOCKS=0 git branch --list`); leave it out if no consistent shape shows. Test it against the current branch name and show the key it extracts.
- **Tracker and project key**: `tracker` from the connector tool names you can see (`jira`, `atlassian`, `trello`) or the remote's host (`github`, `gitlab`); `project-key` from the key prefix the pattern extracts. Leave them out if unsure.
- **Rules paths**: look inside the project only, from the root down: `CLAUDE.md`, `CLAUDE.local.md`, `.claude/CLAUDE.md`, `.claude/rules/*.md`, `AGENTS.md`, `AGENTS.override.md`, `GEMINI.md`, `.agents/rules/*.md`, `CONTRIBUTING.md`, `docs/` files named like conventions, style or architecture, `.github/copilot-instructions.md`, `.github/instructions/**/*.instructions.md`, `.cursor/rules/*.mdc`, `.cursorrules`, and nested per-directory files. User-level files of any agent are never read. Runs find these by themselves, so `rules` lists only convention files they would not find; otherwise leave it out. Report how many rule files were found.
- **Level, autonomy, tests**: not inferred. Their lines stay commented out in the file unless the developer states a choice; an absent or commented key is unset, and the default applies and follows the level. `base` is likewise written only when detected and confirmed. Never write a default value into the file just because it is the default.

## 2. Propose

Show one block, at most about 20 lines: every key of `reference/config-template.md` with its proposed value and origin (unset keys shown as `unset`), then the test location and the number of rule files. In update mode show the existing value, and the re-detected one marked informational where it differs. Then ask, in the same message, one question: accept as shown (in update mode: change nothing), or edit (`key=value`), and **share the config with the team: yes / no** (default no; current value in update mode). Then stop and wait. Do not write anything while waiting; if no answer arrives in this turn (for example a single non-interactive turn), the flow ends there with nothing written.

## 3. Resolve the answer

- "Accept" (any wording) keeps the proposal. `key=value` edits replace the proposed value; check that each key exists in the template and each value is valid (`level`, `autonomy`, `tests` from their lists; `base` an existing branch; `rules` existing files; a `branch-pattern` that compiles and has a capturing group). A bad edit is named and asked again; nothing is written meanwhile.
- `max-cycles`, `retries`, `related-scope` and `extra-lens` are not config keys: refuse them and say they are given on the invocation.
- The share answer sets `share-config`.

## 4. Write

Only now create `.hexamend/` if it is missing, then write:

- `.hexamend/config.md`: the template's front matter with a live line for each key the developer chose or confirmed, and every other key left commented out (`level`, `autonomy`, `base`, `base-branches`, `tests`) or at its template value (`""`, `[]`, `false`); quote a value that contains `:` or `#`. Below it the `# Notes` section: in create mode one line recording the test location; in update mode the existing Notes verbatim.
- `.hexamend/.gitignore`, one entry per line: `*` when `share-config` is false; `*`, `!.gitignore`, `!config.md` when it is true. Rewrite it in update mode so it always matches the final `share-config`.

Read both files back and check the front matter parses and the `.gitignore` lines are exactly as above.

## 5. Shared config and the project's own `.gitignore`

Only when `share-config` is true: run `GIT_OPTIONAL_LOCKS=0 git check-ignore -v .hexamend/config.md`. If a rule in the project's own `.gitignore` (or an ignored parent folder) still hides the file, say which line, and offer to remove or narrow that line. Edit the project's `.gitignore` only after an explicit yes, as a plain file edit, and never as a git operation. On no, or no answer, leave it alone and say the config will stay untracked. With the default (`share-config: false`) the project's `.gitignore` is never offered or touched.

## 6. Finish

Print what was written (the two paths, the number of keys set) and, when shared, that `.hexamend/config.md` and `.hexamend/.gitignore` are now visible to git and that committing them is the developer's decision: nothing was staged, committed or otherwise changed in git.
