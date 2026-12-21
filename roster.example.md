# Worker Roster (`roster.md`) — Example Configuration

> Customize this file (or generate it visually at https://yujunjoe-source.github.io/agent-architect/) to match the AI subscriptions and CLI tools installed on your machine.

## Active Role Mapping

| Role Slot | Tool / Platform | Model / Profile | Notes & Approval Gate |
| :--- | :--- | :--- | :--- |
| **`ORCHESTRATOR`** | Antigravity / Claude Code / Cursor | Default flagship reasoning model | Strategy, specs, summaries, sign-off only |
| **`CODER_PRIMARY`** | Claude Code (`claude`) or Codex (`codex`) | Standard high-capability coding model | Explicit `-m` flag; ask user before using ultra/max-cost tiers |
| **`CODER_LIGHT`** | OpenCode / DeepSeek / GLM / Mini-tier | Fast low-cost coding model | Independent write-lock for tests, scaffolding, small modules |
| **`QA_HETEROGENEOUS`** | Different vendor from `CODER_PRIMARY` | Fast reasoning model (e.g. DeepSeek / GLM / Gemini) | Read-only blind QA & red-team review |
| **`HEAVY_ASYNC_MCP`** | `gemini-desktop` MCP *(optional)* | [gemini-desktop-bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge) | Deep Research, batch PDF (`input_files`), read-only repo review (`input_dir`), 2048px PNG |
| **`DEBATE_REDTEAM`** | Strongest available non-orchestrator model | Read-only sandbox | High-stakes architecture debate only |

## Concurrency & Budget Defaults
- Default parallel wave size: `3–5` workers (reduce to `2–3` if rate-limited or low on quota).
- Requires user approval before use: Ultra/Max pricing tiers, destructive migrations, paid external APIs.
