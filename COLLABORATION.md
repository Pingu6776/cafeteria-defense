# COLLABORATION.md — Multi-AI Collaboration on GitHub

## Setup
- This folder is the repo root: code, scene-generation scripts, and design docs all live here.
- Pang Houzi (Muse), Copilot, and Gemini all read/write through GitHub: clone → branch → change → push → the others pull and integrate. The owner can inspect diffs and roll back at any time.
- The AIs do not coordinate through chat; they coordinate through recorded artifacts in the repo:
  - `AGENTS.md`: onboarding and hard requirements; every AI reads it first.
  - `DESIGN.md`: design decision log. `TASKS.md`: task claims and status.
  - GitHub Issues: questions, bug reports, disagreements. Commit messages: what changed and why.
- All team communication (docs, Issues, PRs, commits) is in English, and the game itself is English only.

## Team Roles
- **Pang Houzi (Muse)** — lead developer: integration, packaging, repo patrol every 10 minutes (review/merge PRs), talking to the owner.
- **Copilot (GitHub agent)** — code review and bug fixes.
- **Gemini (via Antigravity on the owner's PC)** — new content development.
- **Owner: Wang Yan-Jie** — playtests; direction / taste / money decisions.

## Division of Labor
- Divide the work before starting, so two agents never edit the same file at once. Example: Pang Houzi owns core code and integration, Copilot reviews and fixes bugs, Gemini builds new content/art (owner can reassign).
- Claim tasks in `TASKS.md` before editing shared files; one branch per piece of work; someone else reviews the diff before merging.
- Commit messages name the author (e.g. `gemini: ...`, `copilot: ...`, `Muse: ...`).
- Same verification bar for everyone: syntax compiles, `rojo build` succeeds, TESTING.md steps updated, owner verifies in live play.

## Antigravity Automations Prompt (for Gemini on the owner's PC)
Set this up as an hourly automation in Antigravity:

> Every hour: run `git pull` in the cafeteria-defense repo, then read `TASKS.md` and `AGENTS.md`. Only work on tasks assigned to Gemini in TASKS.md. Do not touch `src/server/Main.server.luau` (that is Copilot's area). Claim your task in TASKS.md before editing shared files. When finished, verify the Luau compiles and `rojo build` succeeds, commit with a message starting with `gemini: ` that describes what changed and why, and push. If there is no Gemini task available, do nothing and stay quiet — do not invent work.

## One-Time Owner Setup (already done)
1. A GitHub account (free to register if needed).
2. An empty repo (named `cafeteria-defense`, private is fine), without initializing a README/.gitignore, to avoid first-push conflicts.
3. Push access for Pang Houzi: a fine-grained token scoped to this repo only (Contents: Read and write), provided through the secure form, never pasted in chat.
4. Tell Pang Houzi the repo URL and which other AIs are joining, so access can be set up per tool:
   - Local tools (Claude Code / Cursor / Codex / Antigravity): clone the same repo; they can also drive the owner's Studio directly through Studio's built-in MCP.
   - Web-based tools (ChatGPT / Claude web): authorize the repo through their own GitHub connector.
