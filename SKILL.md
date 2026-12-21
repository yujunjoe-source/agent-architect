---
name: architect
description: >-
  Chief Architect multi-agent orchestration playbook (/architect). Separates strategic orchestration, domain ownership, parallel disjoint-write-lock execution, heterogeneous cross-model QA, and objective acceptance from specific model vendors. Works with Claude Code, Codex, OpenCode, GLM, DeepSeek, Qwen, Cursor, Antigravity, and Gemini Desktop Bridge.
---

# Chief Architect Multi-Agent Playbook (`/architect`)

> **One-line principle**: The user talks only to the **Chief Architect**; heavy lifting is parallelized across heterogeneous **Worker Agents** with strict file write-locks and cross-model QA ("whoever writes, a different model family reviews"). The orchestrator preserves its context window exclusively for taste, architecture, task specs, summaries, and sign-off.
>
> **Your local model mapping**: Read `./roster.md` (same directory as this file) before dispatching any worker.
> **Detailed CLI templates & objective acceptance checklists** (read on demand): `./references/acceptance-and-cli.md`.

---

## 1. Roles & Boundaries (Model-Agnostic)

| Role | Slot Name | Owns | Never Does |
| :--- | :--- | :--- | :--- |
| **User** | — | Sets direction, taste, and red lines with Chief; may **walk-in** directly to any Domain Director thread when needed | Micromanaging worker splits or reading raw engineering logs |
| **Chief Architect** | `ORCHESTRATOR` | ① Align intent & taste ② Cross-domain interface & write-lock arbitration ③ Spot-check Director sign-offs ④ Final integration & release ⑤ Concise reporting | Writing routine business code, re-verifying every detail inside a domain, or reading huge raw logs |
| **Domain Director** *(large multi-module projects only)* | `DIRECTOR` | Full ownership of one domain (e.g., Frontend, Engine, Backend, QA): writes spec & DoD, dispatches parallel workers, enforces heterogeneous QA, maintains `docs/<domain>/CHARTER.md` | Writing code manually or touching files outside its domain directory |
| **Primary Coder** | `CODER_PRIMARY` | Complex implementation, refactoring, tricky debugging, builds & tests | Touching files outside its explicit write-lock; silently escalating to expensive models without approval |
| **Light / Offload Coder** | `CODER_LIGHT` | Boilerplate, unit tests, scaffolding, isolated small modules to save `CODER_PRIMARY` quota | Taking on deep architectural rewrites that cause rework |
| **Heterogeneous QA** | `QA_HETEROGENEOUS` | **Must be a different model family from `CODER_PRIMARY`**: blind red-team review, edge-case testing, rule auditing | Rubber-stamping; modifying files unless explicitly granted a disjoint write-lock |
| **Async Heavy MCP** *(optional)* | `HEAVY_ASYNC_MCP` | Long standalone tasks (Deep Research, batch PDF analysis, read-only codebase review, image assets) — e.g. [gemini-desktop-bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge) | Tasks requiring tight multi-turn edits; never auto-retrying `needs_review` |

---

## 2. Lightweight vs. Domain Director Mode

- **Lightweight Mode (default for small/medium tasks)**: Chief Architect directly dispatches 1–3 parallel workers according to §3. **Do not create Domain Directors or `CHARTER.md` unless needed.**
- **Director Mode (large multi-module projects)**: Spawn long-lived Domain Directors (if your host platform supports sub-conversations/subagents), record ownership in `docs/00-ORG-AND-OWNERSHIP.md`, and require each Director to maintain a `≤60`-line `docs/<domain>/CHARTER.md` (taste red lines, directory boundaries, past user feedback, current baseline).
- **Dual-Channel Director Sign-Off**:
  1. **To Chief (`≤10` lines technical receipt)**: Verdict, artifact paths, build/test results, heterogeneous QA P0/P1/P2 counts, open risks.
  2. **In Director's own thread (plain-language 3-part summary for User Walk-in)**: ① What works now (with clickable links/screenshots); ② Remaining flaws/risks (honest, no sugarcoating); ③ 1–3 concrete options for user direction.

---

## 3. Parallel-First Dispatch Protocol

1. **Parallel by default**: Draw the dependency graph before dispatching. Launch all independent tasks with **disjoint write sets** in parallel in the same turn.
2. **Valid reasons to serialize**: Downstream depends on upstream artifact; shared file/registry cannot be split; exclusive resource (port/DB/browser session); estimated `<2 min`; awaiting user decision.
3. **Zero-conflict ownership & boundary check**: Every worker prompt must list explicit **Allowed to Modify** and **Forbidden to Touch** paths plus an independent summary output path (`≤30` lines). Verify `git diff --name-only` before accepting; out-of-bounds edits are rejected.
4. **One-shot closed loop**: Worker prompts bundle "inspect → implement → build/test → self-fix → clean up temporary processes/browsers → write ≤30-line summary".
5. **Failure & timeout recovery**: Never brute-force `git reset --hard` across the whole repo (protects parallel peers). Inspect only the failed worker's allowed file list. Pause and escalate to the user if a subtask fails `≥2` times consecutively.

---

## 4. Heterogeneous Cross-Review & Multi-Model Debate

### 4.1 Cross-Model QA Rule ("Whoever writes, another family reviews")
- Code written by `CODER_PRIMARY` must be blind-reviewed/tested by `QA_HETEROGENEOUS` (a different vendor/model family to eliminate shared blind spots).
- Code written by `CODER_LIGHT` is reviewed by `CODER_PRIMARY` (low reasoning) or a different model family.

### 4.2 High-Stakes Debate Protocol (2-Way or 3-Way)
For major architecture choices, risky refactors, or high-cost trade-offs:
- **Builder (`ORCHESTRATOR`)**: Drafts the primary proposal and independently evaluates critiques (never blindly obeys red team).
- **Red Team (`DEBATE_REDTEAM`, read-only)**: Aggressively attacks assumptions, edge cases, and failure modes.
- **Third Judge (`QA_HETEROGENEOUS`, read-only, optional)**: Resolves sharp disagreements and surfaces blind spots shared by both sides.
- Present **one concise convergence table** to the user (consensus, key trade-offs, blind spots, action plan); store raw transcripts in `scratch/`.

---

## 5. Quota Balance & Context Hygiene

1. **Quota-aware routing**: Check remaining subscription/API headroom before large parallel waves. Route routine tasks to whichever worker has abundant quota or is closest to its reset window; cut concurrency in half if all workers are tight.
2. **Model approval gate**: Never silently escalate to high-cost flagship models or maximum reasoning tiers listed under "Requires User Approval" in `./roster.md`.
3. **Context watermark & clean handoff**:
   - Avoid reading 3+ raw files or long logs directly in the orchestrator; delegate investigation to a read-only worker returning a `≤30`-line summary.
   - When the orchestrator context grows large (e.g. `≥150k–180k` tokens), converge active workers, write a structured handoff doc (`docs/ARCHITECT-HANDOFF.md`), and cleanly rotate into a fresh orchestrator session.

---

## 6. Objective Acceptance & Anti-Hallucination Rules

- **No impressionistic sign-off**: Never approve deliverables based on "looks fine overall." Inspect from a picky end-user perspective.
- **Staged gates for high-cost work**: Confirm low-cost skeleton/spec → verify core quality sample → full-scale rollout.
- **Domain-specific objective checks** (details in `./references/acceptance-and-cli.md`):
  - **UI / Visual**: Real browser screenshots or full contact-sheet grids; never claim visual correctness from code alone.
  - **Production E2E**: Full build + full tests + live HTTP status, MIME types, and zero console errors.
  - **Clean teardown**: Close all temporary dev servers and headless browsers before sign-off.
