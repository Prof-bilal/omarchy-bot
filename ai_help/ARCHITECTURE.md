# Architecture Blueprint — Omarchy-bot

## 1. High-Level Layers
```text
┌─────────────────────────────────────────────────────────┐
│                gui/ (Phase 2+, Separate)                │
│     n8n-style Visual Editor & Telemetry (API/WS)        │
└───────────────────────────┬─────────────────────────────┘
                            │ Bidirectional YAML/JSON Spec
┌───────────────────────────▼─────────────────────────────┐
│                      core/engine                        │
│  Loop Controller • Escalation Router • Quota Enforcer   │
│                 Responsibility Ledger                   │
└──────────┬────────────────┴────────────────┬────────────┘
           │                                 │
┌──────────▼──────────┐           ┌──────────▼────────────┐
│    core/adapters    │           │    core/isolation     │
│ claude/codex/opencode│          │ git worktree / hooks  │
└─────────────────────┘           └──────────┬────────────┘
                                             │
                                  ┌──────────▼────────────┐
                                  │       Verifier        │
                                  │ Tests / Lint / Build  │
                                  └───────────────────────┘
```

## 2. Module Responsibilities
- **`core/engine`:**
  - Manages the experiment state machine (`pending` → `running` → `verifying` → `passed` | `failed` | `rate_limited`).
  - Enforces `max_iterations`, wall-clock timeouts, and progressive escalation (Tier 1 → Tier 2).
  - Writes immutable records to the **Responsibility Ledger**.
- **`core/adapters`:**
  - Thin wrappers around terminal CLIs (`claude -p --output-format json`, `codex exec --json --output-schema`, `opencode run --format json`).
  - Normalizes exit codes, structured JSON output, and rate-limit/auth errors.
- **`core/isolation`:**
  - Creates an isolated `git worktree` per experiment branch.
  - Runs optional setup hooks (`.env`, deps, dynamic `PORT` offsets).
  - Guarantees zero residue on the user's primary working tree on failure.
- **`Verifier`:**
  - Orchestrator-owned, machine-checkable hook (test suite, linter, build, or custom script).
  - Rejects empty/malformed agent outputs and requires positive verification signals.
- **`gui/` (Phase 2+):**
  - Communicates with `core` over local API/WebSocket; edits the same declarative YAML/JSON spec used by the CLI.
