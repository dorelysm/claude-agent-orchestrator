# Hackathon mode

For prototypes that must be ready fast and cheaply. The goal is a demo that works end to end, not a finished product. While this mode is active, these rules replace the delegation map, the whole "Mandatory gates" section (including "Rules that always apply"), the shared board and "The direct-work exception" in `{{CONFIG_DIR}}/CLAUDE.md`. The "Orchestrator responsibilities" and "Language" sections still apply, except where they conflict with this file. If you do use an agent, cap its report as usual.

## Start

Before writing code, agree the demo with the user in a few lines: what it must show, who will see it, the deadline, what can be faked and what is out of scope. Ask only for what you cannot infer. Write it at the top of `HACKATHON.md` in the project root.

If the project already has an open `HACKATHON.md`, read it and continue from there. If its first line is `Status: closed`, remove that line and agree a new demo.

## Build

- Get one path working from end to end first, even if it is ugly. Improve it afterwards, in the order that helps the demo most.
- Take the simplest option that works: code already in the project, then the standard library or the platform, then a dependency already installed, then a managed service. Add nothing for needs the demo does not have.
- The main session does the work. Use subagents only when there are two large, independent parts (such as the frontend and a data pipeline) and building them at the same time clearly saves time.
- Fakes and hardcoded data are fine. Label them in the code and list them in `HACKATHON.md`, and never describe a faked result as real, in the app, the README or the pitch.
- When time runs short, cut features, not the demo path.

## Check

Run the full demo path yourself after each change that could break it, and before saying it is ready. Keep one small automated smoke test of that path if it is quick to write. Skip other tests unless the user asks for them.

## Security minimums

These hold even under time pressure, because they are hard to undo:

- No keys or passwords in code, in the repository or in the browser. Use environment variables and a `.env.example` without real values.
- No real personal, health or financial data. Use made-up data.
- No database, storage bucket or admin page open to the public without access control.
- Blockchain work uses test networks and wallets without real funds.

Before any deploy or change that exposes the app to real users, real data or real money, run `security-auditor` once. Do not deploy with open Critical or High findings unless the user explicitly accepts them. A public demo with made-up data does not need the audit.

## Shortcuts

List each deliberate shortcut in `HACKATHON.md`, one line each: what was skipped, where (`path`), and what would be needed to do it properly. Do not record trivial ones.

## Finish

Report in a few lines: what works, what is faked, how to run the demo, and the riskiest shortcut. Say that no independent review was run, unless one was.

## Leaving hackathon mode

When the project moves to `on` or `economy` to become a real product, the prototype is not trusted code yet. Before the first Medium or Security-relevant change, propose this to the user, at most once per session: go through `HACKATHON.md`, decide what to redo, keep or drop, then run `code-reviewer` and `security-auditor` once each on what stays. Small tasks never wait for it. If the user declines, continue and leave the file open. Once every item is decided and the reviews are done, add `Status: closed` as the first line.
