# AGENTS.md — Omarchy-bot

> Guide for AI coding agents working in this repository, and specification for how Omarchy-bot wraps external terminal agents.

## 1. Project Overview
**Omarchy-bot** is a local, subscription-first AI operations layer that coordinates existing terminal coding agents (e.g., `claude`, `codex`, `opencode`) using the user's existing CLI login/subscriptions or free tiers—without requiring raw provider API keys.

It runs bounded, isolated experimentation loops (`git worktree` or ephemeral containers), enforces progressive escalation under quota caps, and requires an orchestrator-owned machine-checkable verifier to confirm progress before accepting any result.

## 2. Repository Map
- `AGENTS.md` — This file (agent rules & adapter conventions).
- `docs/design/omarchy_bot.md` — Canonical design & architecture document.
- `ai_help/PRD.md` — Product Requirements Document.
- `ai_help/MVP.md` — Strict Phase 1 MVP scope & acceptance criteria.
- `ai_help/PHASES.md` — Multi-phase roadmap (Phase 1 Core CLI → Phase 2 GUI → Phase 3+).
- `ai_help/ARCHITECTURE.md` — Technical blueprint (`core/engine`, `core/adapters`, `core/isolation`, verifier, ledger).
- `ui/omarchy-bot/` — Native Qt Quick dashboard (chat + settings), C++/QML/CMake like Quiver. No Electron.
- `ai_help/UI_PLAN.md` — Dashboard UI plan and step status.
- `ai_help/archive/` — Historical research, drafts, and review reports.

## 3. Coding & Design Rules for Agents
1. **No raw API keys required:** Never design core features that force users to supply raw OpenAI/Anthropic API keys; always target existing CLI subscription sessions first.
2. **Never mutate the live working tree:** All autonomous experimentation must run in an isolated `git worktree` (or container) with clean teardown on failure.
3. **Orchestrator-owned verification:** Never trust an agent's self-reported success. Every loop iteration must end with an independent, machine-checkable verifier (exit code, test count > 0, non-empty output).
4. **Bounded execution:** Every run must have explicit limits (max iterations, wall-clock timeout, and quota/rate-limit cooldown handling).
5. **Keep core headless-first:** Any declarative config (YAML/JSON) must work via CLI without requiring the Phase 2+ GUI.

## 4. Target External Agent Adapters
Omarchy-bot wraps terminal agents via normalized adapters:
- **Claude Code:** `claude -p --output-format json`
- **Codex CLI:** `codex exec --json --output-schema`
- **OpenCode:** `opencode run --format json`

### Escalation & Quota Rules
- **Tier 1 (Free / Cheap):** Initial hypothesis generation and small fixes.
- **Tier 2 (Paid / Stronger):** Escalate only after `N` failed Tier 1 attempts or when the verifier signals partial progress.
- **Rate-Limit Handling:** Detect `rate_limited` / quota exhaustion signals from CLI stderr/exit codes and apply cooldowns rather than blind retries.
