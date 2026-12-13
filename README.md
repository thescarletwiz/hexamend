# hexamend

hexamend is an agent skill that reviews an implemented branch, package or set of files against its requirements and fixes what it finds, cycle after cycle, until nothing worth fixing is left. Subagents read, review and fix; the main agent keeps the run state and writes a report. It edits the working tree only and never runs a git write. It runs only when you name it explicitly.

## Requirements

- A POSIX `sh`, `find`, `sed`, `awk`.
- `sha256sum` (or `shasum -a 256`).
- `python3` (used by `scripts/checkpoint.sh`).
- `git` for branch reviews (read-only queries only). Outside a repository use `scope=<path> whole`.
- An agent host with subagents; without them the skill runs in a slower degraded mode.

## Install

Pick the route for your host. "Clone" means the shared clone in `~/.agents/skills/hexamend` described under "Other hosts" below.

| Host | Install | Updates | Status |
|---|---|---|---|
| Claude Code | plugin: `/plugin marketplace add thescarletwiz/hexamend`, then `/plugin install hexamend@hexamend-marketplace` | auto-update is an opt-in toggle in `/plugin`; manual: `claude plugin marketplace update hexamend-marketplace` | full run verified |
| Codex | plugin: `codex plugin marketplace add thescarletwiz/hexamend`, then `codex plugin add hexamend@hexamend-marketplace` | manual: `codex plugin marketplace upgrade hexamend-marketplace`; automatic upgrade unconfirmed | full run verified (clone); plugin install verified locally |
| Copilot CLI | plugin: `copilot plugin marketplace add thescarletwiz/hexamend`, then `copilot plugin install hexamend@hexamend-marketplace` | manual: `copilot plugin update hexamend@hexamend-marketplace`; opt-in auto-update via `extraKnownMarketplaces` | plugin install verified locally |
| Cursor | clone | `git -C ~/.agents/skills/hexamend pull` | skill access verified |
| opencode | clone | `git -C ~/.agents/skills/hexamend pull` | skill access verified |
| Mistral Vibe | clone | `git -C ~/.agents/skills/hexamend pull`, then `/reload` | full run verified |
| Antigravity | clone | `git -C ~/.agents/skills/hexamend pull` | documented, untested |
| Gemini CLI | clone | `git -C ~/.agents/skills/hexamend pull`, then `/skills reload` | documented, untested |
| Copilot in VS Code | clone | `git -C ~/.agents/skills/hexamend pull` | documented, untested |
| Amp | clone | `git -C ~/.agents/skills/hexamend pull` | documented, untested |
| Kiro | clone (Kiro IDE: plus a link) | `git -C ~/.agents/skills/hexamend pull` | documented, untested |
| Goose | clone | `git -C ~/.agents/skills/hexamend pull` | documented, untested |
| Cline | clone plus a link | `git -C ~/.agents/skills/hexamend pull` | documented, untested |

Status levels: "full run verified" means a complete hexamend run was executed on that host; "plugin install verified locally" means the plugin was installed from a local copy of the marketplace and the host loaded the skill from it (installing from GitHub not yet verified); "skill access verified" means the host read the skill in scripted mode; "documented, untested" means the route comes from documentation alone.

Install one route per host. A plugin install plus a clone in `~/.agents/skills` loads hexamend twice on hosts that read that folder.

### Claude Code

Inside a session (then `/reload-plugins` or start a new session):

```text
/plugin marketplace add thescarletwiz/hexamend
/plugin install hexamend@hexamend-marketplace
```

One step (Claude Code 2.1.275 or later): `/plugin install hexamend --marketplace thescarletwiz/hexamend`. From a shell:

```sh
claude plugin marketplace add thescarletwiz/hexamend
claude plugin install hexamend@hexamend-marketplace
```

Updating: auto-update is off by default for third-party marketplaces. To turn it on, open `/plugin`, go to Marketplaces, pick hexamend-marketplace and toggle auto-update. To update manually, open `/plugin`, go to Marketplaces and choose Update marketplace, or from a shell:

```sh
claude plugin marketplace update hexamend-marketplace
claude plugin update hexamend@hexamend-marketplace
```

If you previously linked `~/.claude/skills/hexamend`, remove that link, because it conflicts with the plugin:

```sh
rm ~/.claude/skills/hexamend
```

### Codex

From a shell, then start a new Codex session:

```sh
codex plugin marketplace add thescarletwiz/hexamend
codex plugin add hexamend@hexamend-marketplace
```

Codex installs a copy under `~/.codex/plugins/cache/hexamend-marketplace/hexamend/<version>/`.

Updating: run the command below, then start a new session. Codex has an automatic marketplace upgrade, but when it runs is undocumented, so do not rely on it.

```sh
codex plugin marketplace upgrade hexamend-marketplace
```

Codex also reads `~/.agents/skills`: use either the plugin or a clone, not both. When switching to the plugin, remove the clone (`rm -rf ~/.agents/skills/hexamend`) unless another host still uses it.

### Copilot CLI

From a shell:

```sh
copilot plugin marketplace add thescarletwiz/hexamend
copilot plugin install hexamend@hexamend-marketplace
```

Updating, manually:

```sh
copilot plugin update hexamend@hexamend-marketplace
# or every plugin: copilot plugin update --all
```

Auto-update is opt-in: register the marketplace under `extraKnownMarketplaces` with `"autoUpdate": true` in `~/.copilot/settings.json`; see `copilot help config` for the entry's format.

A clone in `~/.agents/skills/hexamend` shadows the plugin (personal skills win), so remove the clone when switching to the plugin, unless another host still uses it.

### Other hosts

Put this folder at `~/.agents/skills/hexamend`:

```sh
mkdir -p ~/.agents/skills
git clone https://github.com/thescarletwiz/hexamend.git ~/.agents/skills/hexamend
```

Updating: these hosts have no install or update command that works with this layout, so nothing updates automatically. To update, run:

```sh
git -C ~/.agents/skills/hexamend pull
```

Cursor, opencode, Mistral Vibe, Antigravity (agy 1.5.16 or later), Gemini CLI, Copilot in VS Code, Amp, Kiro CLI (3.7.1 or later) and Goose read `~/.agents/skills` natively. The others need one extra step, listed in their section under "Host setup".

Then do the setup for your host below. Hosts that do not expand `/hexamend` in scripted mode get this prompt instead (the "non-interactive form"):

```text
Read ~/.agents/skills/hexamend/SKILL.md and follow it with arguments: medium autonomous req=ISSUE-123
```

With a plugin install, put the plugin's copy of `SKILL.md` in that path instead. Scripted runs cannot answer questions, so use `autonomous` there.

## Host setup

### Claude Code: full run verified (2.1.308)

- Install: the marketplace plugin (no symlink); plugin loading also checked on 2.1.335.
- Interactive: `/hexamend medium hybrid req=ISSUE-123`
- Scripted: `claude -p "/hexamend medium autonomous req=ISSUE-123" --permission-mode bypassPermissions` (the tested form; prompts cannot be answered with `-p`, so either bypass them, preferably in a disposable checkout, or pre-approve the needed tools with `--allowedTools`).

### Codex: full run verified from the clone, plugin install verified locally (Codex CLI 0.163.0)

- Install: the marketplace plugin, or the clone (Codex reads `~/.agents/skills` natively); not both.
- Interactive: `$hexamend medium hybrid req=ISSUE-123` in the TUI.
- Scripted: `codex exec --sandbox workspace-write "Read ~/.agents/skills/hexamend/SKILL.md and follow it with arguments: medium autonomous req=ISSUE-123"` (with the plugin, use the `SKILL.md` under `~/.codex/plugins/cache/hexamend-marketplace/hexamend/<version>/`).

### Copilot CLI: plugin install verified locally (1.0.124); full run not yet verified

- Install: the marketplace plugin, or the clone (read natively); a clone shadows the plugin.
- Interactive: `/hexamend medium hybrid req=ISSUE-123`
- Scripted: `copilot --add-dir ~/.agents/skills/hexamend --allow-all-tools -p "Read ~/.agents/skills/hexamend/SKILL.md and follow it with arguments: medium autonomous req=ISSUE-123"` (in `-p` mode Copilot cannot read the skill outside the working directory without `--add-dir`, and shell and edit tools need approval, hence `--allow-all-tools`; with the plugin, use the plugin's folder under `~/.copilot/installed-plugins` in both places).

### Cursor: skill access verified (Cursor CLI 2026.10.19); full run not yet verified

- Install: the clone; reads `~/.agents/skills` (and `~/.claude/skills`, which wins if both exist).
- Updating: `git -C ~/.agents/skills/hexamend pull`.
- Plugin route (documented, untested): `cursor-agent plugin marketplace add https://github.com/thescarletwiz/hexamend` registers the marketplace, then install the plugin in the Cursor app; update with `cursor-agent plugin marketplace update hexamend-marketplace`; no auto-update found. Use it instead of the clone, not with it.
- Interactive: `/hexamend medium hybrid req=ISSUE-123`
- Scripted: `cursor-agent --force -p "/hexamend medium autonomous req=ISSUE-123"` (`-p` refuses an untrusted workspace; `--force`, alias `--yolo`, trusts it and also allows commands, whereas `--trust` alone only trusts the folder and leaves commands needing approval).

### opencode: skill access verified (2.1.2); full run not yet verified

- Install: the clone; reads `~/.agents/skills` natively. No skill install or update command.
- Updating: `git -C ~/.agents/skills/hexamend pull`.
- Interactive: `/hexamend medium hybrid req=ISSUE-123` in the TUI.
- Scripted: `opencode run --auto "Read ~/.agents/skills/hexamend/SKILL.md and follow it with arguments: medium autonomous req=ISSUE-123"`
- To block implicit use entirely, add `permission.skill: {hexamend: deny}` to your opencode config.

### Mistral Vibe: full run verified (vibe 3.0.2)

- Install: the clone; Vibe reads `~/.agents/skills` natively and has no git install or update mechanism.
- Updating: `git -C ~/.agents/skills/hexamend pull`, then `/reload` in a running session.
- Interactive: start `vibe` in the repository, then `/hexamend medium hybrid req=ISSUE-123` (or "use the hexamend skill with these arguments: medium hybrid req=ISSUE-123").
- Scripted: `vibe --workdir . -p "Use the hexamend skill with these arguments: medium autonomous req=ISSUE-123" --agent auto-approve` (prompts cannot be answered with `-p`; `accept-edits` works only with tool approvals configured).

### Antigravity: documented, untested on agy 1.5.16 or later; link and discovery set up on agy 1.4.5

- Install: the clone; agy 1.5.16 or later reads `~/.agents/skills` natively. It installs only from Google's built-in marketplaces, not from a git URL.
- Before 1.5.16 only: `mkdir -p ~/.gemini/config/skills && ln -s ~/.agents/skills/hexamend ~/.gemini/config/skills/hexamend`
- Updating: `git -C ~/.agents/skills/hexamend pull`.
- Interactive: `/hexamend medium hybrid req=ISSUE-123` in `agy`.
- Scripted: `agy -p "/hexamend medium autonomous req=ISSUE-123"` needs tool permission: either an allow rule under `permissions.allow` in `~/.gemini/antigravity-cli/settings.json`, or `agy --sandbox --dangerously-skip-permissions -p "/hexamend medium autonomous req=ISSUE-123"`. `--mode auto` may be unavailable on some accounts.

### Gemini CLI: documented, untested

- Install: the clone; reads `~/.agents/skills` natively. `gemini extensions install` expects a `skills/` subfolder, which this layout does not use, so extensions are not supported.
- Updating: `git -C ~/.agents/skills/hexamend pull`, then `/skills reload`.
- Subagents need `experimental.enableAgents`.
- Interactive: `/hexamend medium hybrid req=ISSUE-123`
- Scripted: the non-interactive form.

### Copilot in VS Code: documented, untested

- Install: the clone; reads `~/.agents/skills` natively.
- Updating: `git -C ~/.agents/skills/hexamend pull`.
- Plugin route (experimental, untested; a root-level `SKILL.md` may not be discovered): set `"chat.plugins.enabled": true` and `"chat.plugins.marketplaces": ["thescarletwiz/hexamend"]` in VS Code settings, then install from "Chat: Open Customizations"; updates arrive with `extensions.autoUpdate` or "Chat: Update Plugins". Use it instead of the clone, not with it.
- Interactive: pick the skill from the chat in agent mode, or paste the non-interactive form.
- Scripted: not applicable.

### Amp: documented, untested

- Install: the clone; reads `~/.agents/skills` natively. `amp skill add` exists but is unverified for a skill at the repository root.
- Updating: `git -C ~/.agents/skills/hexamend pull`.
- Amp also scans `~/.claude/plugins/cache`, so with the Claude Code plugin installed hexamend may appear twice.
- Interactive and scripted: paste the non-interactive form.

### Kiro: documented, untested

- Install: the clone; Kiro CLI 3.7.1 or later reads `~/.agents/skills` natively. Kiro IDE Powers import expects a `skills/` subfolder and is not supported with this layout; IDE users link the clone: `mkdir -p ~/.kiro/skills && ln -s ~/.agents/skills/hexamend ~/.kiro/skills/hexamend`
- Updating: `git -C ~/.agents/skills/hexamend pull`.
- Interactive and scripted: paste the non-interactive form.

### Goose: documented, untested

- Install: the clone; reads `~/.agents/skills` natively. `goose plugin install` expects a root `plugin.json` with a `skills/` subfolder and is not supported with this layout.
- Updating: `git -C ~/.agents/skills/hexamend pull`.
- Interactive and scripted: paste the non-interactive form. Goose delegates only in autonomous mode.

### Cline: documented, untested

- Install: the clone, then link it, because Cline does not read `~/.agents/skills`:

  ```sh
  mkdir -p ~/.cline/skills && ln -s ~/.agents/skills/hexamend ~/.cline/skills/hexamend
  ```

  `cline skill add thescarletwiz/hexamend` also exists, but how it updates is unverified.
- Updating: `git -C ~/.agents/skills/hexamend pull` (the link follows the clone).
- Interactive and scripted: paste the non-interactive form. Cline subagents are read-only, so fixes run inline in the main agent.

## Usage

```text
/hexamend [light|medium|deep] [interactive|hybrid|autonomous] [req=<file|key|URL>] [scope=<path|package|ref>...] [whole] [key=value...]
/hexamend init | update-config | resume[=<run-id>]
```

- Level: `light`, `medium` (default) or `deep`; deeper levels lower the confidence bar and add lenses.
- Autonomy: `interactive` (asks along the way), `hybrid` (default; asks once at the recap, then runs), `autonomous` (never asks).
- `key=value`: `req=` (requirements: file, issue key or URL), `scope=`, `rules=`, `extra-lens=` (repeatable), `base=`, `related-scope=` (`report`, `fix-needed`, `fix-all`), `notes=`, `tests=` (`report`, `cover-fixes`, `full`), `max-cycles=`, `retries=`, and any key of `reference/config-template.md`. `whole` reviews the whole scope rather than the diff to the base branch.
- `init` writes `.hexamend/config.md` after you confirm; `update-config` changes it.
- `resume` continues an interrupted (ABORTED) run, the latest one or `resume=<run-id>`.

Explicit arguments win over `.hexamend/config.md`, which wins over auto-discovery and level defaults.

## Outputs

- Report: `.hexamend/reports/<run-id>.md`, plus a short recap as the agent's final message.
- Run state: `.hexamend/state/<run-id>/`, deleted when the run ends CLEAN; kept for `resume` otherwise.
- `.hexamend/.gitignore` is created with `*` so none of this is tracked.

End states: CLEAN, DONE WITH OPEN ITEMS, or ABORTED (resumable).

## Safety

- Never a git write: no commit, stage, branch or stash, and it never offers one. Git is used only for read-only queries, without optional locks.
- It edits the working tree only, inside each fix's allowed files.
- Every fix attempt is snapshotted first. A fix that breaks tests, writes outside its allowed files or misses the finding is reverted from its snapshot.
- A revert restores only states the run itself wrote; a file you edited meanwhile is kept and reported, never overwritten.
- In `autonomous` mode an unclean revert ends the run as ABORTED (resumable) instead of guessing.
