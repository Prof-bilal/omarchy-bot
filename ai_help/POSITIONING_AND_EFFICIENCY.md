# Positioning, Differentiation & Cost-Efficiency Strategy — Omarchy-bot

> Synthesized from competitor analysis, cost-optimization research, and loop-efficiency research.

---

## 1. Why Omarchy-bot Wins (Positioning Statement)
> **Omarchy-bot is the local, subscription-first AI operations layer that turns your existing terminal coding agents into a reliable, replaceable workforce.** Instead of burning raw API keys or trusting agents that hallucinate success, Omarchy-bot runs bounded experiments in isolated `git worktree`s, enforces an independent machine-checkable verifier, escalates across your free and paid CLI subscriptions only when needed, and preserves your goal and evidence ledger across worker handoffs.

---

## 2. How We Differ From Every Competitor
| Competitor Gap | How Omarchy-bot Solves It |
| :--- | :--- |
| **API Cost Shock** (Cline, Aider, OpenHands burn raw API credits) | **Subscription-First + 3-Tier Cost Ladder:** Pools $0 local/free-tier CLIs first; reserves paid subscriptions (`claude`, `codex`) strictly for escalation. |
| **Hallucinated Success** (Agents claim "done" or game tests) | **Orchestrator-Owned Verifier:** Never trusts agent self-reports; runs deterministic tests/linters outside the agent turn. |
| **Dirty Live Tree / Merge Hell** (Auto-committing on main branch) | **Warm `git worktree` Isolation:** Zero residue on the live working tree; clean teardown on failure. |
| **Session Fragmentation** (Hitting a 5-hour quota wall loses context) | **Portable Responsibility Ledger:** Owns the goal, diff history, and failure evidence so Agent B picks up seamlessly when Agent A hits a rate limit. |
| **Heavy DevOps Overhead** (Docker/sandbox setup required) | **Headless-First CLI + Local Worktrees:** Works out-of-the-box on any git repo; Phase 2+ GUI edits the exact same YAML/JSON spec. |

---

## 3. Making It the Cheapest & Most Budget-Friendly ($0-First)
1. **3-Tier Cost Ladder:**
   - **Tier 0 ($0 Local):** Ollama / `llama.cpp` (`Devstral`, `Qwen3-Coder`) for lint fixes, boilerplate, and simple test failures.
   - **Tier 1 ($0 Cloud Free):** Gemini CLI (free tier) / OpenCode free models for multi-file edits and initial hypotheses.
   - **Tier 2 (Paid Subscription):** `claude -p` / `codex exec` *only* after `N` failed Tier 0/1 attempts **or** when the verifier signals partial progress.
2. **Quota-Aware Cooldown & Failover:** Detect `rate_limited` / 429 / 5-hour rolling cap signals from CLI stderr/exit codes, put that adapter on cooldown, and fail over to the next free/local adapter.
3. **Deterministic Pre-Checks (Zero-LLM Gate):** Run `ruff`/`eslint`/`tsc` and targeted tests *before* invoking any LLM—eliminates 20–40% of wasted turns.
4. **Prompt Caching Layout:** Put static instructions (`AGENTS.md`, tool schemas, Repo Map) at the top prefix and dynamic errors/diffs at the bottom suffix (up to ~90% input cost/quota savings).
5. **Progress-Gated Escalation:** Only escalate to Tier 2 if the verifier shows monotonic progress or after `N` cheap failures; abort fast on zero-progress loops.

---

## 4. Making the Loop Faster & Higher-Yield Than All Others
1. **Fail-Fast Tiered Verification:** Run static checks (ms) → targeted tests (s) → full suite (only if 1 & 2 pass). Never let the agent run `npm test`/`pytest` inside its own turn.
2. **Failure-Only Delta Prompts:** Strip ANSI codes, deduplicate stack frames, and pass only the failing command, last ~15 traceback lines, `±25` line file slices around `file:line`, and current `git diff`.
3. **Warm Worktrees & Shared Dependency Caches:** Reuse warm worktrees (`git reset --hard` + `git clean -fd`) and symlink/share `node_modules`/`.venv` stores so iterations start in <1s instead of cold-installing.
4. **Early Stuck Detection:** Hash `(normalized_git_diff, verifier_error_signature)`. If the same diff or error repeats twice (or diff is empty), abort Tier 1 immediately and escalate or pivot.
5. **Parallel Hypothesis Racing (Tier 0/1):** For ambiguous bugs on $0/cheap models, race 2–3 isolated worktrees in parallel and kill losers as soon as the first one passes.
