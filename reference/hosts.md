# Host notes

Read this file on demand, for the host you are running in: how to launch subagents, how the skill is invoked, where rules files come from, and what limits apply. Facts were checked against the host versions named in each section; sections marked "untested" come from documentation only, and single entries marked "(unverified)" come from outside the researched sources. If a host's real behavior differs from its section, trust what you observe and say so in the recap.

## Spawn tool names

Look in your own tool list for any of these names. If one is present, subagents are available.

- `Agent` / `Task` (Claude Code, Cursor, Amp: same tool, old name `Task`)
- `spawn_agent` (Codex, Cline), with `wait_agent` to collect results
- `task` (Copilot CLI)
- `subagent` (opencode, Kiro)
- `invoke_subagent` (Antigravity)
- `agents.spawn` (Mistral Vibe: not a top-level tool, called as `tools.agents.spawn` inside `run_typescript`)
- `runSubagent` (Copilot in VS Code)
- `delegate` (Goose)
- `codebase_investigator`, `generalist` (Gemini CLI: one tool per agent)

If none is present, do not assume "no subagents": launch one real trivial subagent to prove it. Always ask explicitly for subagents and for parallel launches in the delegation wording (Codex spawns only when asked).

Rules that hold on every host:
- Only the main agent spawns subagents (flat topology, no nesting).
- Use a generic, edit-capable agent type. On Claude Code that is `general-purpose`, never Explore or Plan (they get no rules files and cannot edit).
- Every delegation prompt carries the house-rules digest and the absolute skill directory.
- Default `max parallel fixers` is 4. A section below lowers it only where the host forces that.

## Non-interactive and scripted use

Explicit slash or `$` invocation is unreliable in non-interactive modes (`codex exec`, `copilot -p`, `opencode run`). For scripted use send: read `~/.agents/skills/hexamend/SKILL.md` and follow it with arguments: `<the parameters, for example medium autonomous req=ISSUE-123>`.

If a host gives no base directory for the skill, use `~/.agents/skills/hexamend/` as the skill directory.

## Claude Code

Tested: 2.1.308; plugin install checked on 2.1.335 (--plugin-dir).
- Spawn tool: `Agent` (alias `Task`). Parameters: `description`, `prompt`, `subagent_type`, `model`, optionally `isolation`. Several `Agent` calls in one message run in parallel.
- Invocation: `/hexamend ...` (interactive and `-p`); the text after the name is the argument string.
- Skill dir: comes from the plugin install (marketplace `hexamend-marketplace`, plugin cache `~/.claude/plugins/cache/hexamend-marketplace/hexamend/<commit-sha>/`); Claude Code gives the base directory and relative paths in the skill resolve. A leftover `~/.claude/skills/hexamend` symlink loads a second plugin named hexamend and conflicts ("name already taken"), so remove it.
- Rules files: `CLAUDE.md` (also `.claude/` rules, unverified); subagents receive them except Explore and Plan.
- Question tool: `AskUserQuestion`.
- Model override: the `model` parameter of `Agent` per call; the global settings model does not decide it (unverified). Tiers: fast → `haiku`, default → `sonnet`, strongest → `opus`.
- Known limits: `general-purpose` subagents can edit; subagents cannot spawn subagents. Disabled with `permissions.deny: ["Agent"]`.
- max parallel fixers: 4
- Source: https://code.claude.com/docs/en/skills

## Codex

Tested: Codex CLI 0.163.0.
- Spawn tool: `spawn_agent` (then `wait_agent`). Subagents are spawned only when the prompt asks for them; say "launch N subagents in parallel".
- Invocation: `$hexamend ...` in the TUI. Not available through `codex exec`: use the non-interactive form above.
- Skill dir: reads `~/.agents/skills` natively; symlinks work; relative paths resolve. Plugin install (`codex plugin add hexamend@hexamend-marketplace`, verified from a local marketplace) puts a copy in `~/.codex/plugins/cache/hexamend-marketplace/hexamend/<version>/` and Codex reads it from there; a plugin plus a `~/.agents/skills` clone duplicates the skill.
- Rules files: `AGENTS.md` only (ignores `CLAUDE.md`).
- Question tool: none verified; ask with numbered options in text.
- Model override: set in the spawn call where supported, otherwise inherit.
- Known limits: explicit-only needs `agents/openai.yaml` with `policy.allow_implicit_invocation: false` (shipped). Codex caps concurrent threads; if a spawn is refused, run the remaining fixers in later batches. Subagents can edit. Disabled with `[agents] enabled = false`.
- max parallel fixers: 4
- Source: https://learn.chatgpt.com/docs/build-skills

## Copilot CLI

Skill access verified headless and plugin install verified from a local marketplace: 1.0.124; full run not yet verified. In `-p` mode the skill outside the working directory is readable only with `--add-dir ~/.agents/skills/hexamend`, and shell and edit tools need `--allow-all-tools`.
- Spawn tool: `task` (plus `read_agent`, `write_agent`, `list_agents`). Parallel launches work. Outside its fleet mode the default subagent model may be a cheap one: set the model explicitly where the tool allows it.
- Invocation: `/hexamend` in interactive mode only; `-p` does not expand it, so use the non-interactive form above.
- Skill dir: reads `~/.agents/skills` natively; symlinks and relative paths work. Plugin install (`copilot plugin install hexamend@hexamend-marketplace`) also works; a `~/.agents/skills` clone shadows the plugin (personal skills win).
- Rules files: `CLAUDE.md`, `AGENTS.md`, `.github/copilot-instructions.md`.
- Question tool: none verified; ask with numbered options in text.
- Model override: via the `task` call if supported, otherwise inherit.
- Known limits: the built-in explore agent is read-only; use a general-purpose agent. Explicit-only relies on `disable-model-invocation: true`; whether Copilot honors it is unverified. Subagents can only be disabled with `--excluded-tools task`.
- max parallel fixers: 4
- Source: https://docs.github.com/en/copilot/concepts/agents/about-agent-skills

## Cursor

Skill access verified headless: Cursor CLI 2026.10.19; full run not yet verified. `-p` refuses an untrusted workspace: `--force` (alias `--yolo`) trusts it and allows commands; `--trust` alone only trusts the folder.
- Spawn tool: `Task`. Parallel launches work.
- Invocation: `/hexamend` in interactive mode and with `-p`.
- Skill dir: reads `~/.agents/skills` and also `~/.claude/skills` (the `~/.claude/skills` copy wins and is loaded once); relative paths resolve. A marketplace route (`cursor-agent plugin marketplace add`, then install in the app) is untested.
- Rules files: `CLAUDE.md`, `AGENTS.md`, `.cursor/rules/*.mdc` (only `alwaysApply` rules are auto-loaded; read the others by glob).
- Question tool: none verified; ask with numbered options in text.
- Model override: inherit unless the `Task` call exposes a model parameter.
- Known limits: skills with similar descriptions fire together, so keep the description distinctive. Subagents get the rules files and can edit. No config switch turns subagents off.
- max parallel fixers: 4
- Source: https://cursor.com/docs/context/skills

## opencode

Skill access verified headless: 2.1.2; full run not yet verified.
- Spawn tool: `subagent` (named `task` in 1.x). Use the `general` agent for edit-capable roles. Parallel launches work.
- Invocation: `/hexamend` in the TUI; `opencode run` does not expand it, so use the non-interactive form above.
- Skill dir: reads `~/.agents/skills` natively (wins over `~/.claude/skills`, loaded once); the base directory is given; relative paths resolve.
- Rules files: `AGENTS.md` only.
- Question tool: `question` (unverified).
- Model override: inherit unless the subagent call exposes a model.
- Known limits: the frontmatter metadata `opencode/autoinvoke: "false"` only hides the skill from the model. A hard block of implicit use needs the user to add to their opencode config: `permission.skill: {hexamend: deny}`; explain this to the user if asked, never edit their config yourself. Subagents can be disabled with `permission.subagent: deny`.
- max parallel fixers: 4
- Source: https://opencode.ai/docs/skills

## Antigravity

Tested: `agy` 1.4.5 (link and discovery); native `~/.agents/skills` reading from 1.5.16 is untested (replaces Gemini CLI for free users).
- Spawn tool: `invoke_subagent` (plus `define_subagent`, `manage_subagents`). Use the `self` agent for edit-capable roles; `research` is read-only. Results arrive asynchronously through `send_message`: wait for all of them before continuing.
- Invocation: `/hexamend` in interactive mode and with `-p`.
- Skill dir: 1.5.16 and later read `~/.agents/skills` natively; before 1.5.16 it needs the symlink `~/.gemini/config/skills/hexamend`. Relative paths resolve for implicit use; before 1.5.22 they are lost when the skill is invoked by slash (1.5.22 passes the `SKILL.md` path), so if no base directory is given use the fallback skill directory `~/.agents/skills/hexamend/`.
- Rules files: `GEMINI.md`, `AGENTS.md`, `.agents/rules/*.md` with `trigger: always_on`.
- Question tool: none verified; ask with numbered options in text.
- Model override: inherit unless the agent definition sets one.
- Known limits: subagents get the rules files. Subagents are disabled only by a custom agent with an explicit `tools:` list.
- max parallel fixers: 4
- Source: https://antigravity.google/docs/cli/gcli-migration

## Mistral Vibe

Tested: vibe 3.0.2 (Unified Harness, the default).
- Spawn tool: `tools.agents.spawn({ name, message })` inside a `run_typescript` script; it resolves to the child's reply. Launch in parallel with `Promise.all` over several spawns in one script. A plain spawn inherits the parent's prompt and tools, so it can edit; the built-in `explore` subagent is read-only and is not offered on the Unified Harness. Custom subagents are `~/.vibe/agents/NAME.toml` with `agent_type = "subagent"`.
- Invocation: `/hexamend ...` in interactive mode. With `-p`, send plain text naming the skill and its arguments (tested: "Use the hexamend skill with these arguments: light autonomous req=..."), or the non-interactive form above. `disable-model-invocation: true` hides the skill from the `skill` tool, so the model reads `SKILL.md` as a file.
- Skill dir: reads `~/.vibe/skills` and `~/.agents/skills` (global) and `.vibe/skills`, `.agents/skills` (project); no link needed; after a `git pull` run `/reload`. Use the fallback skill directory `~/.agents/skills/hexamend/`.
- Rules files: `AGENTS.md` (walked up from the working directory, plus `~/.vibe/AGENTS.md`); `CLAUDE.md` is not read.
- Question tool: `ask_user_question`. With `-p` nobody can answer: run with `--agent auto-approve` (or `accept-edits` with tool approvals configured) and an autonomous run.
- Model override: none per spawn; inherit and omit tiers.
- Known limits: subagents are disabled with `enable_subagents = false`; `max_subagents` and `max_concurrent_subagents` (default 32) cap them.
- max parallel fixers: 4
- Source: the built-in `vibe` skill shipped with the CLI

## Gemini CLI

Untested (documentation only); largely replaced by Antigravity.
- Spawn tool: one tool per agent, `codebase_investigator` and `generalist`. Use `generalist` for edit-capable roles. Subagents cannot nest (unverified).
- Invocation: `/hexamend`; an optional `.gemini/commands/hexamend.toml` with `{{args}}` can pass arguments (unverified).
- Skill dir and rules files: `GEMINI.md`; reads `~/.agents/skills` natively (`/skills reload` after an update); extensions are not supported with this layout. Unknown frontmatter keys are expected to be ignored but this is unverified.
- Question tool: none verified; use numbered options in text.
- Model override: inherit.
- Known limits: subagents need `experimental.enableAgents` on; explicit-only is not enforced.
- max parallel fixers: 4
- Source: https://geminicli.com/docs/cli/skills

## Copilot VS Code

Untested (documentation only).
- Skill dir: reads `~/.agents/skills` natively; the experimental agent-plugin route may not discover a root-level `SKILL.md`.
- Spawn tool: `runSubagent` in agent mode; whether it is on by default is unclear.
- Invocation: skill picked from the chat; use the non-interactive form if the slash form is missing.
- Rules files: `.github/copilot-instructions.md`, `AGENTS.md` (unverified).
- Question tool: none verified; use numbered options in text.
- Model override: inherit.
- Known limits: if `runSubagent` is absent, run inline in degraded mode.
- max parallel fixers: 4
- Source: https://docs.github.com/en/copilot/concepts/agents/about-agent-skills

## Kiro

Untested (documentation only).
- Skill dir: Kiro CLI 3.7.1 and later read `~/.agents/skills` natively; Kiro IDE needs the link `~/.kiro/skills/hexamend` (Powers import is not supported with this layout).
- Spawn tool: `subagent`.
- Invocation: follow the non-interactive form.
- Rules files: `AGENTS.md` and its steering files (unverified).
- Question tool: none verified; use numbered options in text.
- Model override: inherit.
- Known limits: unverified parallelism; if a parallel batch is refused, run batches serially.
- max parallel fixers: 4
- Source: https://agentskills.io/specification

## Goose

Untested (documentation only).
- Skill dir: reads `~/.agents/skills` natively; `goose plugin install` is not supported with this layout.
- Spawn tool: `delegate`, available in autonomous mode only; parallel only when asked explicitly.
- Invocation: follow the non-interactive form.
- Rules files: `AGENTS.md` (unverified).
- Question tool: none verified; use numbered options in text.
- Model override: inherit.
- Known limits: ask for parallel delegation in the prompt wording; without it, delegation is serial.
- max parallel fixers: 4
- Source: https://agentskills.io/specification

## Amp

Untested (documentation only).
- Skill dir: reads `~/.agents/skills` natively; also scans `~/.claude/plugins/cache`, so with the Claude Code plugin installed the skill may appear twice.
- Spawn tool: `Task`.
- Invocation: follow the non-interactive form.
- Rules files: `AGENTS.md` (unverified).
- Question tool: none verified; use numbered options in text.
- Model override: inherit.
- Known limits: how to disable subagents is unknown.
- max parallel fixers: 4
- Source: https://agentskills.io/specification

## Cline

Untested (documentation only).
- Skill dir: does not read `~/.agents/skills`; needs the link `~/.cline/skills/hexamend`.
- Spawn tool: `spawn_agent`, but its subagents are read-only. They can run read-only roles (analysts, scouts, lenses, collector, triage, fix-check, report-writer) but cannot edit.
- Fixer and resolver roles run inline: the main agent reads `prompts/fixer.md` or `prompts/resolver.md` and performs the fix itself, one finding at a time, and records the lost isolation in the recap.
- Invocation: follow the non-interactive form.
- Rules files: `AGENTS.md` and `.clinerules` (unverified).
- Question tool: none verified; use numbered options in text.
- Model override: inherit.
- Known limits: no editing subagents.
- max parallel fixers: 1 (fixers run inline)
- Source: https://agentskills.io/specification
