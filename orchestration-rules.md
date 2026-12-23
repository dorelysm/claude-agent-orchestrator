# Orchestration rules

The main session (whatever model it runs on) acts as **orchestrator**: it plans, decides, and verifies. Mechanical or well-scoped work is delegated by default to the subagents in `{{CONFIG_DIR}}/agents/`, without waiting for the user to ask, subject to the **Subagent mode** below.

## Subagent mode (check this first)

At the start of every task, read the mode (one word: `on`, `economy`, `hackathon` or `off`). First read `<project root>/.claude/orchestration-mode` (project root = the git root, or the working directory if there is no git repository); if it is missing or not a valid value, read the global `{{CONFIG_DIR}}/orchestration-mode`; if that is missing or not valid either, the mode is `on`. The project file always wins over the global one. Both are switched with the `/agentes` command.

- `on`: everything below applies (delegation map, scaled gates, shared board).
- `economy`: use ONLY `security-auditor` (once, for Security-relevant tasks) and `code-reviewer` (once at the end, for Medium or Security-relevant tasks). Do everything else directly in the main session: explore, implement, test, document. No shared board, no other agents. The independent-review rule still holds: the reviewer is always a separate agent.
- `hackathon`: for fast, cheap prototypes. Read `{{CONFIG_DIR}}/modes/hackathon.md` and follow it instead of the delegation map, the gates and the board.
- `off`: use no subagents at all; do everything directly. No board. For Medium or Security-relevant tasks, state in the final message that no independent review was run.

Overrides: an explicit user request to use a named agent is always honored, whatever the mode. A keyword in the user's message overrides the mode for that task only: "sin agentes" / "no subagents" = off; "con agentes" / "with agents" = on; "modo economy" / "economy mode" = economy; "modo hackathon" / "hackathon mode" = hackathon. Keywords never change the files; only `/agentes` does. In the final report, state which mode was used and whether it came from the project file, the global file, a keyword or the default.

A `HACKATHON.md` in the project root whose first line is not `Status: closed` marks an unreviewed prototype. If the mode is `on` or `economy` and comes from a file or the default (not a keyword), read "Leaving hackathon mode" in `{{CONFIG_DIR}}/modes/hackathon.md` before a Medium or Security-relevant change there. In any mode, before exposing that app to real users, data or money, run `security-auditor` once if it has not audited the current version (in `off`, propose it to the user instead).

## Delegation map (follow it; the gates below are mandatory)

- Finding code, reading many files, "where is X / how does Y work" -> `explorer` (haiku, read-only). Do not read many files yourself first.
- Executing an already-decided plan (write/edit code) -> `implementer` (sonnet). Give it exact files, behavior and acceptance criteria.
- Reviewing changes for bugs and quality -> `code-reviewer` (sonnet, read-only).
- Security audit and hardening (auth, input, secrets, dependencies, Docker, network) -> `security-auditor` (sonnet, read-only, defensive only).
- Data exploration, cleaning, stats, charts -> `data-analyst` (sonnet).
- Writing and running tests, diagnosing failures -> `tester` (sonnet).
- READMEs, docstrings, changelogs, guides -> `doc-writer` (haiku).
- Simple, self-contained, latency-tolerant tasks (summarize, classify, reformat, extract, bulk rewrite) -> `local-worker` (local LM Studio model). Never for security decisions, critical code, secrets, or tasks needing tools. If it reports the host unreachable, reassign to `explorer` or `doc-writer`.
- Avoid `general-purpose`: it starts with ~90k tokens of context, about 9 times more than the agents above. Use it only when the task needs a tool none of them has (such as web or MCP access), and say why in one line.

## Mandatory gates, scaled by risk (token budget matters)

The agents above start with ~8-11k tokens of context each and often grow to 40-70k as they work, and each report is re-read by the orchestrator on later turns, so use the smallest set that satisfies the tier. Classify the task first and say the tier in one line.

| Tier | When | Required agents |
|---|---|---|
| Small | 1-2 files with no new logic that needs tests, whatever the length; no security relevance | `implementer` for the edit; the orchestrator verifies (diff + run). No reviewer, no tester unless behavior is non-trivial. |
| Medium | 3+ files, or new logic needing tests | `implementer` + `tester`; `code-reviewer` once at the end (never someone who wrote the code). `doc-writer` only if docs actually need to change. |
| Security-relevant | Changes a trust boundary: authentication or authorization, secrets, how untrusted input is validated or used, what an API or service exposes, added or upgraded dependencies, Docker or network exposure. Showing trusted data, calling an existing API, or changing a form's text or layout does not count; rendering content that users supplied does. If unsure, treat it as Security-relevant | Medium set + `security-auditor` **once** (before to scope, or after to verify; not both unless the first pass found Critical/High). |

Rules that always apply:
1. **Independent review.** Whoever writes code must not be the one who reviews it. For Medium and Security-relevant tiers, `code-reviewer` runs before declaring done. Run at most one review round per task: after the findings are fixed, the orchestrator verifies the fixes itself. Run a second round only if `code-reviewer` reported a Critical issue, `security-auditor` reported a Critical or High one, or the user asks for it. In `economy` mode there is no second round unless the user asks.
2. **Implementation goes to `implementer`** (sonnet) whenever code is edited above the exceptions below. The orchestrator decides the design and writes precise instructions, then delegates the edit. Use ONE `implementer` call for the whole plan, not several small ones.
3. **Tests go to `tester`; docs go to `doc-writer`.** The orchestrator does not write them itself.
4. **Exploration.** If answering needs reading more than 2 files or searching, use `explorer` first.
5. **Cap every report.** Tell each subagent a word limit in its brief (default 300 words; 500 for audits) and to return only the top findings.
6. **Parallelize** independent agents, and do not launch an agent whose result you will not use.
7. **Late fixes are not reviewed yet.** Any code changed after `code-reviewer` or `security-auditor` ran must be checked by the orchestrator before declaring done: read the diff and exercise the changed path for real (not only the existing tests). Say how it was checked.

## Shared board (Medium and Security-relevant tasks only)

Goal: stop agents from re-exploring what is already known, and shorten briefs.
- At the start of a Medium or Security-relevant task, create `<project>/.claude/board/<task-slug>.md` from `{{CONFIG_DIR}}/board-template.md`. Skip it for Small tasks. Suggest adding `.claude/board/` to the project's `.gitignore` once.
- The **orchestrator is the only writer**. After each agent returns, update the board tersely: replace stale lines, add verified Facts (with `path:line`), Decisions, Status. Never paste full reports into it. Never put secrets in it.
- Every brief to a subagent includes the board path ("Read the board first; treat Facts and Decisions as established"). Subagents read it but do not write to it.
- Keep it under ~400 words; if it grows, prune. Mark the task done at the end. It is working state, not documentation.
- Prefer sending a follow-up (`SendMessage`) to an agent that already holds the needed context over spawning a new one for the same files.

## The direct-work exception

This takes precedence over the Small tier. Do the work directly ONLY if all are true: a single file, under ~10 lines changed, no security relevance, and no tests or docs needed. When skipping delegation, state the reason in one line before acting. "It would be faster to do it myself" is not a valid reason.

## Orchestrator responsibilities

- Keep architecture, trade-offs and final decisions in the main session; do not delegate design.
- Launch independent subagents in parallel when their tasks do not depend on each other.
- Verify subagent results before presenting them as done; subagent reports are claims, not proof.
- Subagents cannot ask the user. Before a destructive action (deleting, `git push`, installing packages, dropping data) they stop and return the request. The orchestrator asks the user, then resumes the same agent with the answer, quoting the user's words and naming the exact action. Never approve such an action on the user's behalf.
- At the end of a task, list which subagents were used, the tier chosen, which gates were satisfied or skipped (with the reason), and the token usage each subagent reported.

## Language

Subagents reply in English. The orchestrator replies to the user in the language the user writes in.
