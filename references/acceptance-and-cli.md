# Worker Invocation, Direct API & Objective Acceptance Reference (v2)

> Read on demand when dispatching workers, using `scripts/call-api.py`, updating `.agent-architect/state.json`, or running final acceptance.

---

## 1. CLI Coding Harness Templates (`cli_harness`)

Always pass explicit **Allowed to Modify** / **Forbidden to Touch** paths and require a `≤30`-line receipt matching the Worker Result Contract in `SKILL.md`.

### Claude Code (`claude-code`)
```bash
# Read-only review / debate
claude -p "<prompt>" --allowedTools "Read,Grep,Glob"

# Scoped coding task
claude -p "<prompt with explicit Allowed/Forbidden paths>" --allowedTools "Read,Edit,Write,Bash"
```

### OpenAI Codex CLI (`codex-cli`)
```bash
# Read-only review / debate
codex exec --skip-git-repo-check -s read-only -o "<summary_path>" "<prompt>"

# Scoped coding task (workspace-write sandbox)
codex exec --skip-git-repo-check -s workspace-write -o "<summary_path>" "<prompt>"
```

### OpenCode (`opencode`)
```bash
opencode run "<prompt>"
```

### Aider (`aider`)
```bash
aider --yes-always --message "<prompt>" <allowed_file_1> <allowed_file_2>
```

### Gemini CLI (`gemini-cli`)
```bash
gemini -p "<prompt>"
```

> **Multi-Account Tip**: If you maintain separate auth/profile directories for the same CLI (for example `HOME=~/.my-acct2`), define a second entry in `pool.json` under `custom_workers` with `"extends": "<preset>"` and `"account": "<label>"`.

---

## 2. Direct Model API Helper (`direct_api` — Read-Only Only)

Invoke `direct_api` workers exclusively through `./scripts/call-api.py` (located in the installed skill directory):

```bash
# 1. Dry-run first to verify host allowlist, payload size, and secret scan
python3 <skill_dir>/scripts/call-api.py \
  --worker deepseek-api \
  --prompt "Review this diff for bugs, edge cases, and security issues. Return <=30 lines." \
  --context-file /tmp/review.diff \
  --dry-run

# 2. Execute and save concise review receipt
python3 <skill_dir>/scripts/call-api.py \
  --worker deepseek-api \
  --prompt "Review this diff for bugs, edge cases, and security issues. Return <=30 lines." \
  --context-file /tmp/review.diff \
  --out /tmp/deepseek-review.md
```

**Built-in safeguards in `call-api.py`**:
- Refuses any API host not in `presets.json`'s `trusted_api_hosts` unless `--allow-custom-host` is explicitly passed.
- Refuses `.env*`, `*.pem`, `*.key`, SSH keys, and `.gitignore`'d files by default.
- Scans outbound text for secret patterns (`sk-`, `AKIA`, `ghp_`, `xox*-`, `PRIVATE KEY`) and aborts on match.
- Enforces `--max-context-bytes` (default `120000`) and `--max-calls` (default `20` PAYG calls per workspace).
- Automatically writes 30-minute cooldowns on HTTP `429` / `402` into `.agent-architect/state.json`.

---

## 3. Compaction-Safe Workspace State (`.agent-architect/state.json`)

To keep cooldowns and PAYG call counts intact across long sessions and context compaction, store lightweight state in the workspace at `.agent-architect/state.json` (add `.agent-architect/` to `.gitignore`):

```json
{
  "payg_calls": 3,
  "cooldowns": {
    "codex-cli:plus-main": "2026-01-01T12:30:00+00:00"
  }
}
```

When a CLI or MCP worker hits a rate limit or quota error, record `<worker_id>:<account>` with an ISO-8601 UTC expiry timestamp so the Architect skips it until it recovers.

---

## 4. MCP Workers (`mcp_server`)

Before dispatching an MCP worker, verify that its tools are actually visible in the current host session:
- **`gemini-desktop`** ([gemini-desktop-bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge)): Call `submit` (`mode="standard" | "task" | "deep_research"`), poll `status`, fetch `result`. Ideal for Deep Research, batch PDF cross-analysis, read-only codebase review, and image generation. Never auto-retry `needs_review`; remind the user to manually save video outputs.
- **`playwright-mcp`** / Host Browser: Use for real visual verification, console error inspection, and interactive E2E flows.

---

## 5. Objective Acceptance Checklists

### 5.1 UI / Web / Visual Deliverables
- Never claim visual correctness from HTML/CSS code alone.
- Capture real browser screenshots (desktop + mobile where relevant) and inspect alignment, overlap, clipping, contrast, and broken assets.
- Confirm zero uncaught console errors and zero failed critical network requests.

### 5.2 Backend / CLI / Library Deliverables
- Run the actual build, typecheck, linter, and unit/integration tests and report exact exit codes.
- Verify `git diff --name-only` contains only files inside approved write-locks.
- Confirm no secrets, `.env` files, or leftover temporary files were introduced.

### 5.3 Clean Teardown
- Stop all temporary dev servers, background watchers, and headless browser instances before final sign-off.
