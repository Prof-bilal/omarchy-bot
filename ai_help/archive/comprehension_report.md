# Stage 6: Comprehension Test

*   **Target Document:** `docs/design/omarchy_bot.md`
*   **Reviewer:** `egm-comprehension`

--------------------------------------------------------------------------------

**What this proposes**
This document proposes Omarchy-bot, a local, headless AI operations layer that coordinates existing terminal coding agents (such as Claude Code, Codex CLI, and OpenCode) using the user's existing subscriptions or free tiers rather than raw API keys. It runs bounded, isolated experimentation loops in `git worktree` environments (or ephemeral containers) with deterministic `PORT` offsets, enforcing turn, wall-clock, and rate-limit caps. A progressive escalation router starts tasks on free/cheap tiers and escalates to paid/larger tiers only on partial progress or after `N` failed attempts, with an orchestrator-owned Verifier confirming every iteration before accepting results and an append-only Responsibility Ledger recording all runs. Phase 1 delivers the core engine, `claude_code.py` and `opencode.py` adapters, worktree isolation, budget enforcement, verifier, ledger, and CLI (`omarchy run` / `omarchy status`), with a decoupled n8n-style GUI planned for Phase 2+.

**How the existing system works, per this document**
There is no existing Omarchy-bot system described; the document describes the current state as developers manually running individual consumer terminal coding agents (Claude Code, Codex CLI, OpenCode) in interactive sessions. Today, users must manually switch tools on rate limits or model needs, risk burning through 5-hour rolling quotas or leaving broken files, dirty git state, and port conflicts on their live working tree, and lack a shared verification step or audit trail across agents.

--------------------------------------------------------------------------------

### Findings

1. **Severity**: Major
   **Affected Scope**: `Dual-Mode Budget/Quota Enforcer` (lines 21, 55, 164, 168)
   **Discrepancy Description & Rationale**: The document repeatedly references "dual-mode budget/quota caps" and "Dual-Mode Budget/Quota Enforcer (est. $ / turns / time-window)", but never defines what the two modes are. Furthermore, `core/engine/config_schema.yaml` (line 124) only defines `max_iterations`, `max_wall_clock_seconds`, and `max_turns`, and `core/engine/budget.py` (line 144) only enforces turn caps, wall-clock limits, and `rate_limited` cooldowns—neither mentions `est. $` or two distinct modes.

2. **Severity**: Major
   **Affected Scope**: `Progressive Escalation Router` / `Verifier` ("partial progress", lines 27, 72, 156)
   **Discrepancy Description & Rationale**: The escalation router escalates to paid/larger tiers "when the Verifier reports partial progress or after `N` failed cheap attempts." However, `core/engine/verifier.py` (line 148) is only described as checking exit codes and rejecting empty or malformed outputs, and `test_verifier.py` (line 164) mentions `test_count > 0` rejection. The document does not explain what constitutes "partial progress" or how the Verifier signals it.

3. **Severity**: Nit
   **Affected Scope**: `Target Files to Create/Modify` (lines 122–165)
   **Discrepancy Description & Rationale**: The numbered list of target files skips 5 and 9 and duplicates 6 (`1, 2, 3, 4, 6, 6, 7, 8, 10, 11, 12`).

4. **Severity**: Nit
   **Affected Scope**: `Responsibility Ledger` (lines 56, 152, 171)
   **Discrepancy Description & Rationale**: The architecture diagram (line 56) and manual smoke check (line 171) state that the ledger writes JSON and Markdown logs, whereas `core/engine/ledger.py` (line 152) only specifies appending structured JSON/JSONL records.
