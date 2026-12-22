---
description: Switch the subagent orchestration mode (on, economy, off) or show it
argument-hint: on | economy | off | status
---

Manage the file `~/.claude/orchestration-mode` (expand `~` to the user's home directory) (always use the absolute path). Requested value: `$ARGUMENTS`

- If the value is `on`, `economy` or `off` (case-insensitive): write exactly that lowercase word as the only content of the file, then confirm in one line, in the user's language, with its meaning.
- If the value is `status` or empty: read the file (missing or unreadable means `on`) and report the current mode and its meaning.
- Anything else: do not write anything; list the valid values.

Meanings:
- `on`: full orchestration; agents and scaled gates per `~/.claude/CLAUDE.md`, shared board for Medium and Security-relevant tasks.
- `economy`: only `security-auditor` (security-relevant tasks) and `code-reviewer` (Medium or security-relevant tasks) are used; everything else is done directly by the main session; no board.
- `off`: no subagents at all; the main session does everything directly.

An explicit request from the user to use a specific agent always wins over the mode, and a per-task keyword ("sin agentes", "con agentes", "modo economy") overrides it for that task only. Do nothing else and do not launch subagents.
