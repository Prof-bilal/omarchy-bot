# Roadmap & Phases — Omarchy-bot

> Executable plan, not aspirational. Each phase has an entry condition, a checklist, and a
> **Done when** that is machine-checkable. Update the checkboxes as work lands.

**Legend:** `[x]` shipped · `[~]` in progress · `[ ]` not started · `[!]` decided against

---

## Where we are (2026-12-07)

| Area | State | Evidence |
| --- | --- | --- |
| Headless loop (`core/engine`) | `[x]` working | `omarchy-bot run` creates worktree, escalates, verifies |
| Adapters (`claude`, `codex`, `opencode`) | `[x]` basic | `core/adapters.py`, no auth/quota telemetry |
| Worktree isolation | `[x]` basic | create/reset/diff/teardown; no setup hooks, no PORT offsets |
| Verifier | `[x]` | exit code + 15-line error hash, timeout |
| Ledger + `status.json` | `[x]` | JSONL + live bot status |
| `pc-Handler` telemetry | `[x]` | RAM/disk/load → status |
| Chat backend | `[ ]` | `omarchy-bot chat` does not exist yet |
| Dashboard UI (Qt Quick) | `[~]` shell only | `ui/omarchy-bot/`, mock messages, local composer |
| Declarative workflow spec | `[ ]` | no YAML/JSON schema, no `run workflow.yaml` |
| Node canvas (n8n) | `[ ]` | Phase 3 |
| Containers, parallel races | `[ ]` | Phase 4 |
| Tests | `[x]` | `pytest` 3, Qt offscreen 4 |

**Doc ↔ code gaps to remember** (design promises not yet implemented): `BudgetEnforcer`
(wall-clock/turn caps), `auth_expired` normalization, per-worktree `.env`/dependency hooks and
`PORT` offsets, `omarchy status <run-id>` history, accepted-branch handoff/report, and
skill-level `--workflow` config.

---

## Phase 0 — Headless core (baseline, keep green)

Entry: nothing. This is the existing code.

- [x] Normalized adapters wrapping `claude -p --output-format json`, `codex exec --json`, `opencode run --format json`
- [x] `WorktreeIsolation` with branch-per-experiment and forced teardown
- [x] Bounded loop with `max_iterations`, 2-tier escalation, repeated-error stuck detection
- [x] Orchestrator-owned `Verifier` (exit code + signature, timeout)
- [x] Append-only ledger + `status.json` for UI consumers
- [x] `pc-Handler` zero-cost telemetry
- [x] CLI: `run`, `pc-handler`, `status`
- [ ] Harden before anything depends on it:
  - [ ] Wall-clock cap (`timeout_seconds` per run) and turn cap
  - [ ] `auth_expired` detection surfaced separately from `rate_limited`
  - [ ] `git worktree` GC for orphaned worktrees after a crash
  - [ ] Accepted-run report: branch name, diff summary, verifier output

**Done when:** `python3 -m pytest -q` green and `omarchy-bot run --task … --verify …` on a repo with
a failing test produces a passing branch without dirtying the live tree.

---

## Phase 1 — Chat dashboard (current focus)

Entry: Phase 0 green. UI shell exists in `ui/omarchy-bot/`.

### 1.1 Chat contract (backend) — `[ ]`
- [ ] `core/chat.py`: `ChatSession` (JSONL, replay trimmed to `context_turns`), `PromptComposer`, `parse_reply(agent, stdout)` per adapter with raw-stdout fallback
- [ ] `omarchy-bot chat --session --agent --model --message` emitting NDJSON (`start`, `delta`, `done`, `error`) with `--no-stream` for scripts
- [ ] Rate-limit / auth-expired events mirrored into `status.json`
- [ ] `tests/test_chat.py`: prompt composition, all three parsers from fixture JSON, rate-limit path, session trim

**Done when:** `pytest -q` green and one real `omarchy-bot chat` round-trip through `claude` (or `opencode`) prints a reply event.

### 1.2 Wire the dashboard to it — `[ ]`
- [ ] `src/backend.{h,cpp}`: `QProcess` + line-delimited JSON parser, `send()`, `stop()`, chat model exposed to QML
- [ ] Replace the `ListModel` mock in `Main.qml` with the backend model
- [ ] Typing dots driven by `start`→`done`; inline error/rate-limit rows; stop button kills the process
- [ ] Auto-scroll respects the user scrolling up; per-message agent avatar uses the reply's agent

**Done when:** a real question typed in the app renders a real answer, code fences become copyable cards, and killing the CLI mid-answer leaves an error row, not a spinner.

### 1.3 Settings persistence — `[ ]`
- [ ] `core/config.py`: `~/.config/omarchy-bot/settings.json`, atomic write (`temp` + `os.replace`)
- [ ] `omarchy-bot settings get|set <dotted.key>` with the same schema the app writes
- [ ] `omarchy-bot agents --json` → `{name, tier, installed, models}` using `shutil.which`
- [ ] App loads on start, saves on change; missing CLIs grey out in the picker

**Done when:** change agent/model/appearance, quit, relaunch — the choice is still there and `omarchy-bot settings get chat.agent` agrees.

### 1.4 Sessions — `[ ]`
- [ ] List sessions from disk in the sidebar; new chat creates a real session
- [ ] Rename / delete; resume last session on launch
- [ ] Header shows the session title, not a hard-coded string

**Done when:** two sessions survive a restart and stay separate.

### 1.5 Finish the visual pass — `[~]`
- [x] Grok-style shell, brand mark, agent mascots, composer fix, voice placeholder
- [ ] Brand mark as the empty-chat hero; matching About card in Settings (requested, not yet built)
- [ ] Light palette audit (contrast of bubbles, cards, borders, disabled states)
- [ ] Shortcuts: `Ctrl+N` new chat, `Ctrl+,` settings, `Esc` back
- [ ] `omarchy agent look app` captures for dark/light in the repo for review

**Done when:** every surface has been looked at in both modes, no hard-coded color that ignores the theme.

### 1.6 Package it — `[ ]`
- [ ] `cmake --install build --prefix ~/.local` puts `omarchy-bot-ui` in the launcher
- [ ] Decide: PKGBUILD in `omarchy-pkgs`, or local install only
- [ ] README section: install, run, where settings/sessions live

**Done when:** launching from the app launcher works on a clean checkout, with no terminal.

---

## Phase 2 — Declarative workflows + live run view

Entry: Phase 1 shipped. A GUI exists but the engine is still CLI-only in shape.

- [ ] `core/config_schema.yaml` + loader: `task`, `tiers[]`, `limits{max_iterations,max_wall_clock_seconds,max_turns}`, `isolation{hooks,port_base}`, `verifier{command,timeout_seconds}`
- [ ] `omarchy-bot run --workflow workflow.yaml` with CLI flags still working (flags override file)
- [ ] Per-worktree setup hooks: `.env` copy/symlink, dependency cache symlink, deterministic `PORT`
- [ ] `BudgetEnforcer`: wall clock, turns, cooldown after `rate_limited`
- [ ] Run events file (`~/.local/state/omarchy-bot/runs/<id>.jsonl`) the UI can tail
- [ ] Dashboard "Runs" page: live timeline of iterations, adapter, verifier result, rate limits
- [ ] `omarchy-bot status <run-id>` prints the same history headlessly

**Done when:** editing one YAML file changes both what the CLI runs and what the dashboard shows.

---

## Phase 3 — Node canvas (n8n-style)

Entry: Phase 2's workflow schema is stable enough to edit visually.

- [ ] Graph model: nodes = task / tier / verifier / loop-gate; edges = order and escalation
- [ ] Canvas QML: pan/zoom, drag nodes, connect ports, minimap; same visual language as the tool cards
- [ ] Bidirectional config: canvas ⇄ `workflow.yaml`, with diff preview before save
- [ ] Node inspector: prompt, model, limits, verifier command
- [ ] Run overlay on the canvas: node state (`idle`/`working`/`passed`/`failed`/`rate_limited`) from the run events
- [ ] Validation: cycles, missing verifier, unreachable tier

**Done when:** a workflow can be built by dragging, saved as YAML, run from the CLI, and watched live in the canvas.

---

## Phase 4 — Advanced autonomy

- [ ] Ephemeral container isolation alongside worktrees (`docker`/`podman`), opt-in per workflow
- [ ] Parallel hypothesis racing (2–3 worktrees, first pass wins, losers killed)
- [ ] Cross-session continuity: resume a paused responsibility with ledger context
- [ ] Community adapter/verifier plugins (entry points, versioned contract)
- [ ] Multi-bot crew view: `pc-Handler` + coding bots in one dashboard, using the existing `status.json` contract

**Done when:** a workflow can race two free-tier agents in containers and hand the winner to the user for review, with the whole run reproducible from the ledger.

---

## Cross-cutting rules (apply to every phase)

1. No raw API keys; subscription CLIs only.
2. Nothing runs in the live tree; worktree or container per experiment.
3. Agent self-reports are never trusted; a verifier decides.
4. Every run is bounded (iterations, wall clock, quota cooldown).
5. Config stays CLI-first; the dashboard is a view over the same files.
6. Text from agents/CLIs is `Text.PlainText` in QML; no rich text, no remote loads.

---

## Start here

Phase 1.1 — `core/chat.py` + `omarchy-bot chat`. It is the only thing blocking a working chat
dashboard, it needs no UI changes, and it is testable entirely headlessly.
