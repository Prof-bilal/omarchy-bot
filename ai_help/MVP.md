# MVP Scope (Phase 1) — Omarchy-bot

> **Goal:** Ship a minimal, rock-solid headless CLI that runs bounded, isolated, verified experimentation loops using existing terminal agents.

## 1. What IS in the MVP
- **Headless CLI:** Single entry point to run a task/experiment from a declarative config or CLI flags.
- **2–3 Normalized Agent Adapters:**
  - `claude` (`claude -p --output-format json`)
  - `codex` (`codex exec --json --output-schema`)
  - `opencode` (`opencode run --format json`)
- **Git Worktree Isolation (`core/isolation`):**
  - Create a dedicated `git worktree` per experiment branch.
  - Clean teardown on failure/abort; promote/merge or output diff on success.
- **Bounded Loop Controller (`core/engine`):**
  - Hard `max_iterations` and `timeout_seconds` caps.
  - Basic `rate_limited` detection and cooldown/stop.
  - Simple 2-tier escalation (Tier 1 cheap/free → Tier 2 paid after `N` failures).
- **Machine-Checkable Verifier:**
  - Run user-defined shell command (e.g., `pytest`, `npm test`, `cargo test`) and check exit code.
- **Basic Responsibility Ledger:**
  - Append-only JSONL or SQLite log of runs, iterations, agent used, duration, and verifier outcome.

## 2. What is OUT of the MVP (Deferred to Phase 2+)
- n8n-style node-based visual GUI.
- Ephemeral Docker/container isolation (start with `git worktree`).
- Multi-user / cloud / remote daemon orchestration.
- Complex dollar-cost metering across opaque subscription windows (use turn/time/rate-limit caps first).
- Plugin marketplace.

## 3. MVP Definition of Done
1. User can run `omarchy run` on a repo with a failing test or task.
2. Omarchy-bot spins up an isolated `git worktree`, invokes Tier 1 agent, and runs the verifier.
3. On failure, it retries/escalates within `max_iterations` without touching the main working tree.
4. On verifier pass, it reports the passing branch/diff and logs the run in the ledger.
