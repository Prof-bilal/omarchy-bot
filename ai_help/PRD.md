# Product Requirements Document (PRD) — Omarchy-bot

- **Status:** Draft
- **Canonical Design:** [omarchy_bot.md](file:///home/abullah/Projects/Omarchy_bots/docs/design/omarchy_bot.md)

## 1. Problem Statement
Developers increasingly rely on consumer AI coding subscriptions (Claude Code, Codex CLI, OpenCode) rather than pay-per-token API keys. Coordinating these tools manually has three major gaps:
1. **Manual, single-agent execution:** Users must pick agents manually, babysit interactive sessions, and switch tools on rate limits.
2. **Unbounded cost & environment risk:** Running autonomous retry loops on a live working tree risks burning 5-hour rolling quotas or leaving dirty git state, broken files, and port conflicts.
3. **No shared verification or audit trail:** Terminal agents report success inconsistently; without an independent verifier and ledger, multi-step automation is unsafe.

## 2. Target Users
- Solo developers & power users with 1+ AI coding subscriptions who want bounded, unattended experimentation.
- Teams/maintainers who want reproducible, git-diffable AI workflows.

## 3. Core Capabilities & Functional Requirements
1. **Subscription-First Agent Coordination**
   - Wrap existing terminal agents (`claude`, `codex`, `opencode`) using existing CLI login/subscription state.
   - Normalize outputs, exit codes, and error/rate-limit signals.
2. **Bounded, Isolated Experimentation**
   - Execute each experiment iteration in an isolated `git worktree` (or ephemeral container).
   - Enforce hard limits: max iterations, wall-clock timeout, and quota/cooldown caps.
   - Leave zero untracked files or uncommitted changes on the user's primary working tree.
3. **Progressive Escalation Routing**
   - Route small/initial tasks to free or cheap tiers first.
   - Escalate to stronger/paid tiers only after `N` failed cheap attempts or partial verifier progress.
4. **Machine-Checkable Verification**
   - Run an orchestrator-owned verifier (test suite, linter, build command, or custom script) after every iteration.
   - Reject empty/malformed outputs and require explicit positive signals (e.g., `exit_code == 0`, `test_count > 0`).
5. **Responsibility Ledger**
   - Record every experiment branch, agent invocation, quota/time consumed, and verification result linked to the initiating user intent.
6. **Declarative Core + Future Visual GUI**
   - Define agent types, tasks, and strategies in YAML/JSON so workflows are version-controllable and runnable headlessly.
   - Support a separate n8n-style node-based GUI in Phase 2+ editing the same declarative spec.

## 4. Non-Goals
- Building a new LLM inference engine or hosting models.
- Requiring raw provider API keys for core functionality.
- Executing unisolated autonomous loops directly on the user's live working tree.
