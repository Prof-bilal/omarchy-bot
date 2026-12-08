# Native Omarchy Shell UI & Unified Bot Crew (`pc-Handler` + Coding Bots)

> **Partially superseded.** The chat/dashboard UI is now a standalone Qt Quick app, not a Quickshell
> bar widget — see `UI_PLAN.md` and `ui/omarchy-bot/`. The bot-crew and `pc-Handler` design below still
> stands; only the "bar widget + popup card" entry point is dropped.

---

## 1. Product Vision: "Your OS-Native AI Crew on the Omarchy Bar"
Instead of a heavy Electron app, Omarchy-bot appears directly on the **Omarchy bar/dock** as a live **AI Crew**:
- **Coding Bots:** Fixing bugs, running tests in isolated `git worktree`s.
- **System-Ops Bots (e.g., `pc-Handler`):** Monitoring RAM, CPU, and disk, and stabilizing the PC safely.

Each bot has a **live avatar** on the bar/popup that reflects real `core/engine` state:
- `idle` (calm/dim)
- `working` (animated/moving indicator using `Style.duration(...)`)
- `stabilized` / `passed` (brief success highlight)
- `alert` / `rate_limited` (`active: true` urgent theme highlight)

---

## 2. Native QML / Quickshell Architecture
- **Plugin Location:** `~/.config/omarchy/plugins/<user>.omarchy-bot/`
- **Entry Points:**
  - `manifest.json` (`schemaVersion: 1`, `kinds: ["bar-widget"]`, `entryPoints.barWidget: "BarWidget.qml"`)
  - `BarWidget.qml`: Extends `BarWidget` (`qs.Commons`, `qs.Ui`), wraps `WidgetButton`, renders bot avatars + animated working state.
  - `PopupCard`: Opens on click to show active bots, current task, RAM/CPU/iteration telemetry, and quick actions (pause, undo, inspect ledger).
- **Daemon Communication:**
  - Headless `omarchy-bot` daemon writes a lightweight JSON status file (or exposes a local Unix socket/HTTP endpoint).
  - QML reads state cleanly (with `textFormat: Text.PlainText` on all daemon text for safety, and `botStatus` instead of reserved `state` property).
  - Follows Omarchy theme, `Style.space()`, `Style.duration()`, and i18n (`i18n/en.json`) live.
- **Testing:** Validated with `omarchy plugin validate` and visually inspected with `omarchy agent look plugin --set botStatus=working`.

---

## 3. `pc-Handler` (System-Ops Bot) Design
`pc-Handler` reuses the exact same `core/engine` + `Verifier` + `Responsibility Ledger` architecture:
1. **Zero-Cost Telemetry Loop ($0 LLM):** Polls `/proc/meminfo`, `/proc/loadavg`, `df`, and top RSS/CPU processes every 5–10s.
2. **Threshold-Gated Trigger:** Fires only on sustained breach (e.g., RAM > 85% for 3 polls, Disk > 90%, or runaway process > 90% CPU for 60s).
3. **Safe, Reversible Remediation:**
   - **Protected Allowlist:** Never touches `systemd`, `Hyprland`, `Xwayland`, `pipewire`, `dbus`, `sshd`, or active editor/terminal.
   - **Tier 1 (Deterministic, Undoable):** Clean caches, `renice +15`, or `SIGSTOP` (pause) instead of blind `kill -9`.
   - **Tier 2 (LLM-Assisted Diagnosis):** Only if deterministic steps fail, invoke a CLI agent in read-only diagnostic mode.
4. **Deterministic Verifier:** Confirms RAM/CPU actually dropped below threshold after action.
5. **Responsibility Ledger:** Logs before/after metrics, exact command run, and its **undo command** (`SIGCONT`, `renice 0`).
