---
description: Switch the subagent orchestration mode (on, economy, hackathon, off), globally or per project, or show it
argument-hint: on | economy | hackathon | off | status | default [project]
---

Manage the orchestration mode files. Requested value: `$ARGUMENTS`

- Global file: `{{CONFIG_DIR}}/orchestration-mode` (always use this absolute path).
- Project file: `<project root>/.claude/orchestration-mode`. It wins over the global one in that project. Project root = the git root, or the working directory if there is no git repository.
- If the project path and the global path are the same file (the project root is the home folder), there is only the global file: refuse `project`/`proyecto` and `default`, write nothing, and say why.

Values are case-insensitive; a file contains only the lowercase word.

- `on`, `economy`, `hackathon` or `off` alone: write that word to the global file, then confirm in one line, in the user's language, with its meaning. If the project file exists with a valid mode, also say that it still wins in this project. When `hackathon` is written to the global file, also say that it will apply to every project without its own mode, and that `/agentes hackathon proyecto` limits it to this one.
- `on`, `economy`, `hackathon` or `off` followed by `project` or `proyecto`: write that word to the project file (create `.claude/` if needed) and leave the global file alone. Confirm the same way.
- `default` (with or without `project`/`proyecto`): make the project follow the global mode again by writing the word `default` to the project file, only if that file exists. `default` is not a valid mode, so the global file applies. If the project file does not exist, write nothing and say the project already follows the global mode.
- `status` or empty: read both files and report the effective mode and its meaning, which file it comes from, and both values. A missing or invalid project file means the global one applies; if that is also missing or invalid, the mode is `on`.
- Anything else: do not write anything; list the valid values.

Meanings:
- `on`: full orchestration; agents and scaled gates per `{{CONFIG_DIR}}/CLAUDE.md`, shared board for Medium and Security-relevant tasks.
- `economy`: only `security-auditor` (security-relevant tasks) and `code-reviewer` (Medium or security-relevant tasks) are used; everything else is done directly by the main session; no board.
- `hackathon`: fast, cheap prototypes per `{{CONFIG_DIR}}/modes/hackathon.md`; the main session builds, the demo path is run after each change that could break it, fixed security minimums; an audit only before going public with real users, data or money.
- `off`: no subagents at all; the main session does everything directly.

An explicit request from the user to use a specific agent always wins over the mode, and a per-task keyword ("sin agentes", "con agentes", "modo economy", "modo hackathon") overrides it for that task only. Do nothing else and do not launch subagents.
