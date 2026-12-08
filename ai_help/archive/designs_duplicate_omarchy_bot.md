# Omarchy-bot

* **Author:** Prof-bilal
* **Date:** 2026-12-04

## Overview

Omarchy-bot is a user-owned, subscription-first AI operations layer that coordinates existing terminal agents (such as Codex, OpenCode, and Claude Code) without requiring raw API keys. It routes small, medium, and large tasks across free and paid tiers under a user-defined budget or quota cap (for example, $5 or a turn/time-window limit). Instead of stopping at passive research, it runs bounded, isolated experimentation loops—trying different approaches, testing, and verifying outcomes until a defined positive sign is found or a hard limit is reached—while preserving responsibility continuity. Users can customize agent types, tasks, and experimentation strategies at the core, with a separate n8n-style node-based GUI layer for visual workflows and bot/UI customization.

## Analysis

### Core Tensions & Contradictions
- **Subscription-first orchestration vs. CLI fragility:** Consumer terminal agents (Codex CLI, OpenCode, Claude Code) are built for interactive or semi-interactive use, not uniform headless RPC. Relying on consumer subscription sessions (OAuth/browser cookies/CLI login state) can break silently on token expiry, rate-limit walls, or upstream CLI flag/output format changes.
- **Dollar budget caps vs. opaque subscription quotas:** Subscription tiers often enforce time-windowed quotas (such as 5-hour rolling windows) rather than exact per-token dollar metering, making a strict "$5 cap" hard to compute without estimation or hybrid accounting.
- **Autonomous experimentation vs. bounded cost and blast radius:** Running "try until positive signs are found" loops risks burning through quotas or leaving broken state on the user's machine.
  - *Inventive Resolution (Progressive Escalation Routing):* Run cheap or free-tier agents first for hypothesis generation and initial attempts; escalate to paid-tier agents only when a machine-checkable verifier signals partial progress or after N failed cheap attempts.
- **Visual node-based customization vs. scriptable, version-controllable core:**
  - *Inventive Resolution (Bidirectional Config-as-Graph):* The n8n-style GUI edits the exact same declarative workflow spec (YAML/JSON) that CLI users write, so visual workflows are git-diffable and runnable headlessly.

### Recommended Architecture & Boundaries
- **`core/engine`:** Loop controller, dual-mode budget/quota enforcer (estimated dollar caps where metered; token/turn/time-window quotas where subscription-bound), state machine, and an immutable **Responsibility Ledger** linking every experiment branch, agent invocation, cost/quota consumed, and verification result back to the initiating user intent.
- **`core/adapters`:** Thin, normalized **Agent Adapters** wrapping headless CLI modes (`claude -p --output-format json`, `codex exec --json --output-schema`, `opencode run --format json`), exit-code normalization, and interactive prompt handling.
- **`core/isolation`:** Deterministic workspace isolation (`git worktree` per experiment branch with per-worktree setup hooks for `.env`/dependencies, dynamic `PORT` offsets, or ephemeral containers) so failed approaches leave zero residue and parallel runs do not collide.
- **Verification Hook:** Every loop iteration terminates in an orchestrator-owned, machine-checkable **Verifier** (test suite, linter, build command, or custom script) that independently checks `test_count > 0` and rejects empty/malformed outputs before accepting an experiment.
- **`gui/` (Separate Layer):** A visual editor and telemetry viewer communicating with `core` via a local API/WebSocket, ensuring headless CLI/daemon operation works independently.

## Goals vs. Non-Goals

* **In-Scope Goals:**
  * Coordinating existing terminal agents (Codex, OpenCode, Claude Code) using the user's existing subscriptions or free tiers without requiring API keys.
  * Bounded, isolated experimentation loops (`git worktree` or container isolation) with machine-checkable verification hooks.
  * Tiered task routing (free/small models for small tasks, paid/larger models for medium/hard tasks) under dual-mode estimated budget and quota caps.
  * Customizable agent types, tasks, and experimentation strategies in the core engine.
  * A separate n8n-style node-based GUI layer for visual workflow building and bot/UI customization (Phase 2+).
* **Out-of-Scope Non-Goals:**
  * Building a new LLM inference engine or requiring users to manage raw provider API keys.
  * Running unisolated experiments directly on the user's live machine/working tree.
  * Unbounded "never stop" loops without hard iteration, time, or quota limits.
  * Coupling the core orchestration runtime to the GUI (the core must run headlessly).

## Alternatives Weighed

* **Building a custom inference engine / requiring raw API keys:** Rejected by author—users want to plug in their existing paid subscriptions (Codex, Claude Code) or free tiers (OpenCode) without managing API keys.
* **Running experiments directly on the user's live machine:** Rejected by author—failed experiments must be isolated (e.g., `git worktree` or containers) so they cannot break the user's environment.
* **Coupling the n8n-style GUI directly into the core runtime:** Rejected during architecture review—the GUI must be a separate layer over a declarative core spec so headless CLI/daemon execution and git-diffable configs work independently.

## Key Decisions & Staging for Next Steps

1. **MVP Wedge (Phase 1):** Single-repo `git worktree` isolation + 2 terminal agent adapters + one bounded experimentation loop with a machine-checkable verifier and CLI/JSON/Markdown run logs.
2. **Phase 2+:** n8n-style node-based GUI layer, custom bot/UI/icon customization, and multi-machine distributed runners.
3. **Next Design Steps (`/egm-draft`):**
   - Formalize the **Agent Adapter** contract (inputs, streaming events, quota/cost telemetry, cancellation).
   - Define the **Responsibility Ledger** schema and **Isolation** primitive.
   - Validate subscription-tier rate-limit/quota detection across Codex, OpenCode, and Claude Code before promising exact dollar caps.
