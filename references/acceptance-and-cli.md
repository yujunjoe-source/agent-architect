# Reference: Safe CLI Templates & Objective Acceptance Checklists

> Read on demand before dispatching CLI workers or running final acceptance.

## A. Portable CLI Dispatch Templates

> **Security note**: Keep sandbox/approval flags enabled by default. Only relax sandboxing inside isolated disposable environments if you explicitly understand the risk.

### A.1 Claude Code CLI (`claude`)
```bash
claude -p "$(cat <<'EOF'
Role: <Primary Coder / Read-Only QA>
Allowed to modify: <explicit file/dir list, or READ-ONLY>
Forbidden to touch: <everything else>
Goal & DoD: <clear acceptance criteria>
Output: Write a <=30-line summary to scratch/<task>-summary.md
EOF
)" --model "<model-id>"
```

### A.2 Codex CLI (`codex`)
```bash
codex exec --skip-git-repo-check \
  -m "<model-id>" \
  -c model_reasoning_effort="<low|medium|high>" \
  -o "scratch/<task>-summary.md" \
  "$(cat <<'EOF'
<Role, goal, Allowed/Forbidden file list, build/test commands, <=30-line summary requirement>
EOF
)"
```

### A.3 OpenCode / DeepSeek / GLM / Custom CLI (`opencode`)
```bash
opencode run -m "<provider/model-id>" --title "<short-task-name>" \
  "$(cat <<'EOF'
<Role, Allowed/Forbidden file list (default READ-ONLY for QA), exact checks, P0/P1/P2 findings, <=30-line summary>
EOF
)"
```

### A.4 Async Heavy MCP (`gemini-desktop-bridge`)
1. Always call `health` first; if offline/paused, route to fallback workers.
2. Call `submit` with a unique `request_id` (`kind`: `research` / `deep_research` / `pdf_analysis` / `code_review` / `image` / `general`).
3. Continue parallel work immediately; poll `status` / `result` only at workflow checkpoints.
4. Never auto-retry `needs_review`; if `quota_exceeded`, notify user to switch accounts and call `resume`.
5. For `kind="video"`, remind the user to manually click Save once generation completes.

---

## B. Objective Acceptance Checklists (Anti-Hallucination)

1. **Write-Lock Audit**: Run `git diff --name-only` after every coding worker finishes. Reject any out-of-bounds modification.
2. **Visual / UI Verification**: Never approve UI changes from code alone. Capture real browser screenshots (desktop + mobile where relevant); for batch generated assets, assemble a contact-sheet grid and inspect every cell.
3. **Production Build & Smoke Check**: Run full production build and full test suite. On a live server port, verify HTTP 200 status, correct MIME types for static assets, and zero console errors/warnings.
4. **Zero Resource Leaks**: Close all temporary headless browsers, Playwright sessions, and temporary dev servers before reporting completion.
