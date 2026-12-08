# Stage 7: Critic Review

*   **Target Document:** `docs/design/omarchy_bot.md` (`FeatureRange: 1..115`)
*   **Reviewers:** `egm-design`, `egm-structural`, `egm-style`

--------------------------------------------------------------------------------

## Design Critic (`egm-design`)

1. **Severity:** Major
   **Affected Scope:** `FeatureRange: 1..115` (Standard Compliance — Risks & Mitigations)
   **Finding & Recommendation:** The reviewed range (`1..115`) ends at `## Alternatives Considered` and contains no **Risks & Mitigations** section, which is required by `feature-spec-standard.md` (lines 23–27, 38). Ensure a dedicated Risks & Mitigations section is present and covers failure modes, security/sandboxing boundaries, and scalability limits.

2. **Severity:** Major
   **Affected Scope:** `core/adapters` (lines 76–82)
   **Finding & Recommendation:** The design assumes consumer CLIs (`claude -p --output-format json`, `codex exec --json --output-schema`, `opencode run --format json`) provide stable JSON schemas and explicit `rate_limited` / `auth_expired` events. In practice, consumer CLI flags and output formats change without semver guarantees, and CLIs may hang on interactive TTY prompts or emit unstructured stderr on errors.
   **Recommendation:** Document how adapters handle PTY/TTY allocation, non-interactive timeouts, schema version drift, and fallback regex/exit-code parsing when structured JSON events are absent.

3. **Severity:** Major
   **Affected Scope:** `core/isolation` (lines 84–87)
   **Finding & Recommendation:** Running `git worktree` per iteration with dependency installation hooks can cause severe disk bloat and slow startup times (e.g., duplicating `node_modules` or build caches). Furthermore, deterministic `PORT` offsets only prevent port collisions—they do not isolate shared local state such as SQLite/Postgres databases, Redis, or files written outside the worktree. There is also no mention of worktree cleanup/GC on crash or `SIGINT`.
   **Recommendation:** Specify dependency caching/linking strategies (e.g., hardlinks/shared stores), clarify what state is *not* isolated by `git worktree` alone, and define a cleanup/GC mechanism for orphaned worktrees.

4. **Severity:** Major
   **Affected Scope:** `core/engine` Quota & Budget Enforcer (lines 71–73)
   **Finding & Recommendation:** The spec claims to enforce `max_quota` and track 5-hour rolling windows, but consumer subscription CLIs do not expose remaining quota balances—only opaque rate-limit errors after the fact.
   **Recommendation:** Clarify that `max_quota` is enforced via proxy metrics (turn count, wall-clock time, and cooldown backoff on `rate_limited` signals) rather than exact provider quota balances.

5. **Severity:** Nit
   **Affected Scope:** Orchestrator-Owned Verifier & Branch Acceptance (lines 89–91)
   **Finding & Recommendation:** The spec states that the Verifier marks an experiment branch as "accepted," but does not explain how an accepted `git worktree` branch is surfaced or merged back to the user's primary working tree, nor how Verifier timeouts/flaky tests are handled. Add a brief note on the post-acceptance handoff and Verifier timeout behavior.

--------------------------------------------------------------------------------

## Structural (`egm-structural`)

1. **Severity:** Nit
   **Affected Scope:** `FeatureRange: 1..115` (end of range, line 115)
   **Discrepancy Description & Rationale:** The `Risks & Mitigations` (or `Risks & Limits`) section required by `feature-spec-standard.md` does not appear within lines 1–115.

--------------------------------------------------------------------------------

## Style (`egm-style`)

1. **Severity:** Nit
   **Affected Scope:** Line 41 (`## Technical Plan (Architecture)`)
   **Style Rationale:** Synonym redundancy in "operate on the exact same source of truth." Simplify to "operate on the same source of truth."

2. **Severity:** Nit
   **Affected Scope:** Lines 26, 85 (`## Goals`, `core/isolation`)
   **Style Rationale:** "leave zero residue" is slightly metaphorical. Consider "leave no untracked files or uncommitted changes" for technical precision.

3. **Severity:** Nit
   **Affected Scope:** Lines 102, 108, 114 (`## Alternatives Considered`)
   **Style Rationale:** Redundant phrasing in "**Reason for Rejection:** Rejected by author: ...". Drop "Rejected by author:" since the bullet label already establishes the rejection.
