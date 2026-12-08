# Stage 9: Implementation Readiness Test

*   **Target Document:** `docs/design/omarchy_bot.md` (`DetailedRange: 123..182`)
*   **Reviewers:** `egm-implementation-readiness`, `egm-codebase-details`, `egm-style`

--------------------------------------------------------------------------------

## Style (`egm-style`)

No findings. The text is dry, direct, and factual, with no hyperbole, filler, subjective judgments, or uncalibrated claims.

--------------------------------------------------------------------------------

## Implementation Readiness (`egm-implementation-readiness`)

**Verdict:** Fails the Implementation Readiness Standard. The Detailed Implementation Plan is a high-level module summary rather than an actionable, zero-decision blueprint.

### Findings

1. **Severity:** Blocker
   **Affected Scope:** Lines 129–167 (`core/engine/config_schema.yaml`, `core/adapters/base.py`, `core/engine/ledger.py`)
   **Finding & Guidance:** Core data structures and schemas are not defined. An implementer has to invent:
   - The exact YAML/JSON schema, field types, defaults, and validation mechanism for `config_schema.yaml`.
   - The exact fields, types, and class definitions (e.g., `dataclass` vs `TypedDict` vs `BaseModel`) for `AdapterEvent` and `AdapterResult` in `core/adapters/base.py`.
   - The JSONL file path convention and exact record schema for `ResponsibilityLedger` in `core/engine/ledger.py`.

2. **Severity:** Blocker
   **Affected Scope:** Lines 137–143 (`core/adapters/claude_code.py`, `core/adapters/opencode.py`)
   **Finding & Guidance:** Adapter parsing and error-detection rules are unspecified. The plan does not document the expected JSON keys/event shapes from `claude -p --output-format json` or `opencode run --format json`, nor the exact exit codes, regexes, or error strings used to classify `auth_expired` and `rate_limited`.

3. **Severity:** Blocker
   **Affected Scope:** Lines 145–151, 161–163 (`worktree.py`, `budget.py`, `loop.py`)
   **Finding & Guidance:** Key runtime behaviors and method contracts are left to the implementer:
   - `WorktreeManager`: exact method signatures, experiment branch naming format, `PORT` offset calculation formula, and hook failure handling.
   - `BudgetEnforcer`: exact cooldown duration/backoff strategy when `rate_limited` occurs.
   - `ExperimentLoop`: where escalation threshold `N` is configured, and what happens to a passing worktree on success (keep branch, merge, or output patch).

4. **Severity:** Major
   **Affected Scope:** Lines 165–167 (`core/cli.py`) & Target Files list (Lines 127–172)
   **Finding & Guidance:** `core/cli.py` does not specify the CLI library (`argparse`, `click`, `typer`), exit codes, or `omarchy status <run-id>` output format. Additionally, `pyproject.toml` (or equivalent dependency/entrypoint manifest) is missing from the Target Files list, even though the plan requires `pytest`, `ruff`, `mypy`/`pyright`, YAML parsing, and an `omarchy` CLI entrypoint.

5. **Severity:** Major
   **Affected Scope:** Lines 123–179 (Phasing & Checkpoints)
   **Finding & Guidance:** The plan lists all 11 file groups as a single flat block without incremental phases or checkpoints verifying a buildable/testable state after each phase.

--------------------------------------------------------------------------------

## Codebase Details (`egm-codebase-details`)

1. **Major — Missing Packaging & Dependency Manifest (`Target Files to Create/Modify`, lines 127–172)**
   - The plan proposes Python modules, a YAML schema, a `omarchy` CLI entrypoint (`omarchy run`, `omarchy status`), `pytest`, `ruff`, and `mypy`/`pyright`, but does not include `pyproject.toml` (or `requirements.txt`) in the Target Files list.
   - Under the Zero-Decision Rule, the implementer is left to choose core dependencies (e.g., `pyyaml` vs. `ruamel.yaml`, `typer` vs. `click` vs. `argparse`, `pydantic` vs. `jsonschema`, `pytest-asyncio`) and how the `omarchy` console script is registered.

2. **Major — Unspecified Schemas & Data Contracts (`config_schema.yaml`, `base.py`, `ledger.py`, lines 129–135, 157–159)**
   - `core/engine/config_schema.yaml`: Does not specify the schema format (JSON Schema vs. example YAML), field types, required vs. optional fields, defaults, or how `tiers` and `isolation` hooks are structured.
   - `core/adapters/base.py`: Does not define the fields/types of `AdapterEvent` and `AdapterResult`.
   - `core/engine/ledger.py`: Does not specify the ledger file path (e.g., `.omarchy/ledger/<run-id>.jsonl`) or the JSONL record schema.

3. **Major — Unspecified Operational Constants, Heuristics & State (`worktree.py`, `budget.py`, `loop.py`, `claude_code.py`, `opencode.py`, `cli.py`, lines 137–167)**
   - `claude_code.py` / `opencode.py`: No concrete JSON event shapes, exit-code mappings, or regex/string patterns are specified for detecting `auth_expired` and `rate_limited`.
   - `worktree.py`: No formula/range is given for deterministic `PORT` offsets, nor whether failed-worktree cleanup also deletes the experiment branch.
   - `budget.py` / `loop.py`: Cooldown duration/backoff for `rate_limited` events and the escalation threshold `N` (and where `N` is configured) are omitted.
   - `cli.py`: `omarchy status <run-id>` does not specify where run state is read from or its output format.

4. **Nit — Test File List Mismatch (lines 169–175)**
   - Line 175 (`Verification Plan`) lists `ledger` under `pytest tests/unit/`, but `tests/unit/test_ledger.py` is omitted from item 11 in `Target Files to Create/Modify` (line 169).
