# Omarchy-bot

*   **Author:** Prof-bilal
*   **Status:** Draft
*   **Date:** 2026-12-04

--------------------------------------------------------------------------------

## Overview

Omarchy-bot is a local, subscription-first AI operations layer that coordinates existing terminal coding agents (such as Codex CLI, OpenCode, and Claude Code) using the user's existing subscriptions or free tiers rather than raw API keys. It routes small, medium, and large tasks across tiers under a user-defined budget or quota cap. Instead of stopping at passive research, it runs bounded, isolated experimentation loops—trying approaches, running tests, and verifying outcomes—until a machine-checkable positive signal is found or a hard limit is reached. Users can customize agent types, tasks, and experimentation strategies in the core engine, with a separate n8n-style node-based GUI planned for Phase 2+.

## The Problem

Developers increasingly rely on consumer AI coding subscriptions (such as Claude Code, Codex CLI, and OpenCode) rather than raw pay-per-token API keys. However, coordinating these tools today has three practical gaps:

1.  **Manual, single-agent execution:** Users must manually pick which agent to run, babysit interactive sessions, and switch tools when a task hits a rate limit or needs a stronger model.
2.  **Unbounded cost and environment risk:** Running autonomous retry loops directly on a live working tree risks burning through 5-hour rolling subscription quotas or leaving broken files, dirty git state, and port conflicts on the user's machine.
3.  **No shared verification or audit trail:** Terminal agents report success in inconsistent formats. Without an independent verifier and a record of which agent ran, what it changed, and how much quota it used, users cannot safely automate multi-step experimentation.

Omarchy-bot solves this by wrapping existing terminal agents in normalized adapters, running each experiment in an isolated workspace (`git worktree` or container), enforcing progressive escalation under dual-mode budget/quota caps, and requiring an orchestrator-owned verifier to confirm progress before accepting any result.

## Goals

*   **Subscription-first agent coordination:** Coordinate existing terminal agents (Codex CLI, OpenCode, Claude Code) using the user's existing CLI login/subscription state or free tiers, without requiring raw provider API keys.
*   **Bounded, isolated experimentation:** Run every experiment iteration in an isolated `git worktree` (or ephemeral container) with hard iteration, time, and quota limits so failed attempts leave zero residue on the live working tree.
*   **Progressive escalation routing:** Route small or initial hypothesis tasks to free/cheap tiers first, escalating to paid/larger models only when a machine-checkable verifier signals partial progress or after N failed cheap attempts.
*   **Dual-mode budget and quota enforcement:** Enforce user-defined caps using estimated dollar costs where metered, and turn/token/time-window quotas where subscription-bound.
*   **Machine-checkable verification:** Terminate every loop iteration with an orchestrator-owned verifier (test suite, linter, build command, or custom script) that checks `test_count > 0` and rejects empty or malformed outputs.
*   **Declarative, customizable core:** Allow users to customize agent types, tasks, and experimentation strategies via a declarative spec (YAML/JSON) that works headlessly and can be edited later by a separate Phase 2+ n8n-style GUI.

## Non-Goals

*   **Building a new LLM inference engine:** Omarchy-bot orchestrates existing terminal agents; it does not host models or require users to manage raw provider API keys.
*   **Unisolated live-machine execution:** Experiments will not run directly against the user's primary working tree.
*   **Unbounded loops:** "Try until it works" loops without hard iteration, wall-clock, or quota caps are explicitly out of scope.
*   **Coupling the core runtime to a GUI:** The core engine must run headlessly via CLI/daemon; the n8n-style visual editor (Phase 2+) is a separate layer over the same declarative spec.

## Technical Plan (Architecture)

Omarchy-bot is structured as a headless core runtime (`core/`) with an optional, decoupled visual layer (`gui/` in Phase 2+). All configuration is stored in a declarative YAML/JSON workflow spec so CLI runs and future GUI edits operate on the exact same source of truth.

### System Architecture

```text
+-------------------------------------------------------------------+
|                        User / CLI / Daemon                        |
|              (or Phase 2+ n8n-style GUI via Local API)            |
+---------------------------------+---------------------------------+
                                  | Declarative Workflow Spec (YAML/JSON)
                                  v
+-------------------------------------------------------------------+
|                           core/engine                             |
|  - Loop Controller & Progressive Escalation Router                |
|  - Dual-Mode Budget/Quota Enforcer (est. $ / turns / time-window) |
|  - Immutable Responsibility Ledger (run logs: JSON / Markdown)    |
+-------+-------------------------+-------------------------+-------+
        |                         |                         |
        v                         v                         v
+---------------+       +-------------------+       +---------------+
| core/adapters |       |  core/isolation   |       |   Verifier    |
| - Claude Code |       | - git worktree    |       | - Test suite  |
| - Codex CLI   |       | - .env/deps hooks |       | - Linter/Build|
| - OpenCode    |       | - PORT offsets    |       | - Custom hook |
+---------------+       +-------------------+       +---------------+
```

### Core Components

1.  **`core/engine` (Loop Controller, Escalation Router, & Responsibility Ledger)**
    *   **Loop Controller:** Executes bounded experimentation loops (`max_iterations`, `max_wall_clock_seconds`, `max_quota`). Each iteration selects an agent tier, provisions an isolated workspace, runs the agent, and invokes the Verifier.
    *   **Progressive Escalation Router:** Starts with free or low-cost tiers (e.g., OpenCode free tier or smaller models) for hypothesis generation and initial patches. Escalates to paid/larger tiers (e.g., Codex CLI, Claude Code) only when the Verifier reports partial progress or after `N` failed cheap attempts.
    *   **Dual-Mode Budget & Quota Enforcer:** Tracks usage in two modes depending on what the underlying CLI exposes:
        *   *Metered mode:* Estimates dollar cost from reported token counts and model pricing tables.
        *   *Subscription mode:* Tracks turns, wall-clock time, and rolling time-window rate-limit signals (e.g., 5-hour rolling windows) detected from CLI exit codes and stderr/JSON events.
    *   **Responsibility Ledger:** An append-only log (written as structured JSON and human-readable Markdown) linking every experiment branch, agent invocation, estimated cost/quota consumed, and Verifier outcome back to the initiating user intent.

2.  **`core/adapters` (Normalized Agent Adapters)**
    *   Wraps consumer terminal agents in a uniform headless contract:
        *   `claude -p --output-format json` (Claude Code)
        *   `codex exec --json --output-schema` (Codex CLI)
        *   `opencode run --format json` (OpenCode)
    *   **Adapter Contract:** Accepts `(prompt, workspace_path, timeout, env)` and emits normalized events (`started`, `output_chunk`, `rate_limited`, `auth_expired`, `completed`, `failed`) plus normalized exit codes and token/turn telemetry where available.
    *   **Auth & Rate-Limit Detection:** Explicitly detects OAuth/session expiry and rate-limit walls so the engine can pause, switch tiers, or surface a clear re-login prompt rather than failing silently.

3.  **`core/isolation` (Deterministic Workspace Isolation)**
    *   Creates an isolated `git worktree` (e.g., `.omarchy/worktrees/<run-id>-<iter>`) per experiment branch so failed attempts leave zero residue on the user's primary working tree.
    *   Runs per-worktree setup hooks (copying/symlinking `.env`, installing dependencies if needed) and assigns deterministic `PORT` offsets so parallel experiment runs do not collide.
    *   Supports optional ephemeral container isolation for tasks requiring OS-level sandboxing.

4.  **Orchestrator-Owned Verifier**
    *   Runs outside the agent's control at the end of every iteration.
    *   Executes the configured check (test suite, linter, build command, or custom script), enforces `test_count > 0`, and rejects empty or malformed outputs before any experiment branch is marked as accepted.

5.  **`gui/` (Phase 2+ Separate Layer)**
    *   A standalone n8n-style node-based visual editor and telemetry viewer communicating with `core/engine` over a local HTTP/WebSocket API. The core runtime has zero compile-time or runtime dependency on `gui/`.

## Alternatives Considered

### Alternative A: Building a Custom Inference Engine / Requiring Raw API Keys

*   **Pros:** Direct per-token billing telemetry, uniform HTTP streaming APIs, and no dependence on third-party CLI flags or OAuth login states.
*   **Cons:** Forces users to obtain, fund, and manage separate raw API keys even when they already pay for consumer subscriptions (Codex, Claude Code) or use free tiers (OpenCode).
*   **Reason for Rejection:** Rejected by author: users want to plug in their existing paid subscriptions or free tiers without managing raw API keys.

### Alternative B: Running Experiments Directly on the User's Live Working Tree

*   **Pros:** Zero setup overhead for `git worktree` or container provisioning, and immediate access to local uncommitted state and running services.
*   **Cons:** Failed experiments leave dirty git state, broken dependencies, or port conflicts on the user's machine, and parallel experimentation is unsafe.
*   **Reason for Rejection:** Rejected by author: failed experiments must be isolated (via `git worktree` or containers) so they cannot break the user's environment.

### Alternative C: Coupling the n8n-Style GUI Directly into the Core Runtime

*   **Pros:** Faster initial prototyping of visual state inspection and single-process deployment.
*   **Cons:** Prevents headless CLI/daemon execution, makes workflow definitions harder to version-control and diff in Git, and forces UI dependencies onto server or terminal-only environments.
*   **Reason for Rejection:** Rejected by author: the GUI must be a separate layer over a declarative core spec so headless CLI/daemon execution and git-diffable configs work independently.

## Detailed Implementation Plan

Phase 1 (MVP Wedge) delivers single-repo `git worktree` isolation, normalized adapters for two terminal agents (plus a third adapter stub/config), the bounded experimentation loop with progressive escalation, dual-mode budget/quota enforcement, the orchestrator-owned Verifier, and JSON/Markdown Responsibility Ledger logs.

### Target Files to Create/Modify

#### 1. `core/engine/config_schema.yaml` (Create)
*   **Type / Scope:** Declarative Workflow Schema
*   **Proposed Changes:** Define the YAML/JSON schema for workflows: `task` prompt, `tiers` (ordered list of agent adapters and model/tier settings), `limits` (`max_iterations`, `max_wall_clock_seconds`, `estimated_dollar_cap`, `max_turns`), `isolation` (`worktree` vs `container`, setup hooks, base `PORT`), and `verifier` (`command`, `min_test_count`, `timeout_seconds`). Necessary so CLI runs and the future Phase 2+ GUI share one git-diffable specification.

#### 2. `core/adapters/base.py` (Create)
*   **Type / Scope:** Agent Adapter Contract
*   **Proposed Changes:** Define the `AgentAdapter` interface (`run(prompt, workspace_path, timeout, env) -> AsyncIterator[AdapterEvent]`) and normalized `AdapterEvent` / `AdapterResult` types (`started`, `output_chunk`, `rate_limited`, `auth_expired`, `completed`, `failed`, plus optional token/turn telemetry). Necessary to decouple `core/engine` from agent-specific CLI flags and output formats.

#### 3. `core/adapters/claude_code.py` (Create)
*   **Type / Scope:** Claude Code Adapter
*   **Proposed Changes:** Implement `AgentAdapter` wrapping `claude -p --output-format json`. Parse JSON output events, normalize exit codes, and detect OAuth/session expiry or 5-hour rolling rate-limit messages into `auth_expired` and `rate_limited` events.

#### 4. `core/adapters/codex_cli.py` (Create)
*   **Type / Scope:** Codex CLI Adapter
*   **Proposed Changes:** Implement `AgentAdapter` wrapping `codex exec --json --output-schema`. Parse JSONL/JSON stream events, normalize exit codes, and map rate-limit/auth errors to `AdapterEvent`.

#### 5. `core/adapters/opencode.py` (Create)
*   **Type / Scope:** OpenCode Adapter
*   **Proposed Changes:** Implement `AgentAdapter` wrapping `opencode run --format json` for free/low-cost tier execution and initial hypothesis generation.

#### 6. `core/isolation/worktree.py` (Create)
*   **Type / Scope:** Deterministic Workspace Isolation
*   **Proposed Changes:** Implement `WorktreeManager` to create `.omarchy/worktrees/<run-id>-<iter>` on a dedicated experiment branch, execute per-worktree setup hooks (`.env` copy/symlink, dependency install), assign deterministic `PORT` offsets per parallel/sequential run, and clean up failed worktrees on exit.

#### 7. `core/engine/budget.py` (Create)
*   **Type / Scope:** Dual-Mode Budget & Quota Enforcer
*   **Proposed Changes:** Implement `BudgetEnforcer` supporting both metered mode (estimating dollar cost from token telemetry and a configurable pricing table) and subscription mode (enforcing turn caps, wall-clock limits, and cooldowns on `rate_limited` events).

#### 8. `core/engine/verifier.py` (Create)
*   **Type / Scope:** Orchestrator-Owned Verifier
*   **Proposed Changes:** Implement `Verifier` to execute the configured test/lint/build command inside the isolated worktree, parse test counts, enforce `test_count > 0`, and reject empty or malformed agent outputs before accepting any iteration.

#### 9. `core/engine/ledger.py` (Create)
*   **Type / Scope:** Responsibility Ledger
*   **Proposed Changes:** Implement `ResponsibilityLedger` to append structured JSON records and human-readable Markdown summaries per run/iteration, linking user intent, experiment branch, adapter used, quota/cost consumed, and Verifier result.

#### 10. `core/engine/loop.py` (Create)
*   **Type / Scope:** Loop Controller & Progressive Escalation Router
*   **Proposed Changes:** Implement `ExperimentLoop` coordinating `WorktreeManager`, `BudgetEnforcer`, `AgentAdapter`, `Verifier`, and `ResponsibilityLedger`. Implements progressive escalation: start on free/cheap tier, escalate to paid/larger tier only on partial Verifier progress or after `N` failed cheap attempts, and halt immediately on hard limits or `auth_expired`.

#### 11. `core/cli.py` (Create)
*   **Type / Scope:** Headless CLI Entrypoint
*   **Proposed Changes:** Provide `omarchy run <workflow.yaml>` and `omarchy status <run-id>` commands so users can run bounded experimentation loops headlessly without any GUI dependency.

#### 12. `tests/unit/test_adapters.py`, `tests/unit/test_budget.py`, `tests/unit/test_verifier.py`, `tests/integration/test_worktree_loop.py` (Create)
*   **Type / Scope:** Unit & Integration Tests
*   **Proposed Changes:** Add unit tests for adapter event normalization (including `rate_limited` and `auth_expired` cases), dual-mode budget enforcement, and Verifier `test_count > 0` rejection; add an integration test running a mock agent loop in a temporary `git worktree` and verifying zero residue on the primary working tree.

### Verification Plan

*   **Unit Tests:** `pytest tests/unit/` (adapters, dual-mode budget enforcer, verifier, ledger).
*   **Integration Tests:** `pytest tests/integration/test_worktree_loop.py` verifying isolated `git worktree` creation, `PORT` offset assignment, progressive escalation, and clean teardown.
*   **Static Analysis & Linting:** `ruff check core/ tests/` and type-checking (`mypy core/` or `pyright`).
*   **Manual E2E Smoke Check:** Run `omarchy run` against a sample repo with a deliberately failing test and confirm the loop escalates, passes verification in an isolated worktree, writes JSON/Markdown ledger logs, and leaves the primary working tree clean.

--------------------------------------------------------------------------------

*Drafted with EGM*
