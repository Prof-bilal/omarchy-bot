# Stage 5: Initial Zoom Out Review

*   **Target Document:** `docs/design/omarchy_bot.md`
*   **Reviewers:** `egm-zoom-out`, `egm-inventive-catalyst`

--------------------------------------------------------------------------------

## Inventive Catalyst Review

No false compromise detected.

--------------------------------------------------------------------------------

## Zoom Out Review

**Overall Assessment:** Pass with Major/Nit findings. Context is sufficient, the root problem is clear, and the architecture avoids low-level code weeds. However, there are a few YAGNI and over-engineering risks in the Phase 1 MVP scope.

### Findings

1. **Severity:** Major
   **Affected Scope:** `core/engine` — Dual-Mode Budget & Quota Enforcer (Lines 73–75, 148–150)
   **Simplicity Rationale:** The document's core premise and Non-Goals explicitly state that Omarchy-bot is *subscription-first* and does *not* require raw API keys. Implementing a "metered mode" with configurable model pricing tables and dollar-cost estimation from token telemetry is YAGNI for Phase 1. Subscription CLIs are governed by turn limits, wall-clock caps, and `rate_limited` signals—drop metered dollar estimation from Phase 1.

2. **Severity:** Major
   **Affected Scope:** Orchestrator-Owned Verifier (`core/engine/verifier.py`, Lines 29, 93, 152–154)
   **Simplicity Rationale:** Requiring the generic Verifier to "parse test counts" and enforce `test_count > 0` across arbitrary user-configured commands (test suites, linters, builds, custom scripts) introduces brittle, tool-specific parsing logic. For Phase 1, rely on exit codes (and optionally non-empty stdout/stderr) rather than building a universal test-count parser.

3. **Severity:** Nit
   **Affected Scope:** `core/engine/config_schema.yaml` & `core/isolation` (Lines 89, 126)
   **Simplicity Rationale:** Phase 1 MVP only delivers `git worktree` isolation, so including a `worktree` vs `container` switch in the Phase 1 schema is speculative. Keep the isolation boundary clean, but defer container configuration fields until container isolation is actually built.

4. **Severity:** Nit
   **Affected Scope:** `core/engine/ledger.py` (Lines 76, 156–158) & Adapter Scope (Lines 120, 132–142)
   **Simplicity Rationale:**
   - Writing both structured JSON and human-readable Markdown on every iteration duplicates output logic; write structured JSON/JSONL in `ledger.py` and format for humans in `omarchy status` if needed.
   - Line 120 states Phase 1 delivers two adapters plus a stub, while lines 132–142 list all three adapters (`claude_code.py`, `codex_cli.py`, `opencode.py`) for creation. Align the target files with the two-adapter MVP scope.
