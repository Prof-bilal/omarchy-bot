# Omarchy-bot

A local, subscription-first AI operations layer for your machine. Omarchy-bot
coordinates the terminal coding agents you already have — `claude`, `codex`,
`opencode` — using your existing CLI logins and free tiers instead of raw
provider API keys.

Every experiment runs in an isolated `git worktree` under hard iteration and
time caps, and a result is only accepted when an orchestrator-owned verifier
says so. Nothing an agent reports about itself is trusted.

This repository holds the design and MVP documents, the Python core skeleton
(engine, adapters, isolation, verifier, ledger) and the Phase 2 Qt Quick
dashboard.

![The crew page](docs/images/crew.png)

## Why

- **No API keys.** The agents authenticate themselves; Omarchy-bot drives their
  CLIs. Your subscription stays the unit of cost.
- **Never the live tree.** Experiments happen on their own worktree and are
  torn down on failure.
- **Orchestrator-owned verification.** Exit code, a non-zero test count, real
  output — a machine-checkable signal decides, not the agent's summary.
- **Bounded.** `max_iterations`, wall-clock timeouts, and cooldowns when a
  provider signals `rate_limited` instead of blind retries.
- **Progressive escalation.** Tier 1 (free/cheap) gets the first attempts;
  Tier 2 (paid/stronger) is only reached after `N` failures or partial
  progress.
- **Headless first.** Everything is declarative config plus CLI; the GUI is a
  view onto the same spec.

## The dashboard

The dashboard is a Qt Quick app that lives in the top bar of an Omarchy
session. It shows what the crew is doing and gives you the approvals and
verification trail without reading log files.

| Screen | What it does |
| --- | --- |
| **Crew** | The bots on this machine, their role, status and current task. Filter by team, jump into a chat, hire a new bot. |
| **Plugins** | Installed integrations with their settings, auth state and a confirm step before disconnecting one. |
| **Runs** | Every bounded loop with its iteration counter and check count, plus a summary rail with the verifier checks, diff and iterations. |
| **Run page** | One run, full width: the whole log, the worktree's diff, every check and every iteration, with `Copy log` and the abort control. |
| **Approvals** | Anything that needs a human: outbound writes, money, destructive shell, publishing. |
| **Pulse** | Live activity across the fleet — what started, what passed, what got blocked and why. |
| **Brief** | A daily and weekly digest of what was done, with the archive of previous weeks. |
| **Memory** | The notes and sessions behind the bots, searchable by text and filterable by theme. |
| **Models** | Which agent backs which tier, quota state and fallback order. Each card opens a connect/repair drawer: live status, `Test connection`, and a sign-in command for an expired session. |
| **Ledger** | The core's `.omarchy_bot/ledger.jsonl`, live: every run started, iteration verified, rate limit and machine alert, filterable, with the raw record on click and `Copy JSONL`. |
| **Bot page** | One bot in depth: its plugin bindings, recent runs, memory and settings. |
| **Chat** | Conversation with attachments, slash commands, streamed replies and the tool-call/run cards for anything it actually executed. |
| **Settings** | Appearance, agents and models, permissions, notifications, budget and limits, shortcuts, data, and About — persisted to disk. |
| **Notifications** | The inbox for what the settings above produce: failed verifiers, waiting approvals, cooldowns and finished briefs, with jump-to-screen and `Mark all read`. |

While an agent is rate limited, a countdown strip sits under the top bar showing
the cooldown window, the reroute and a dismiss control, so a `rate_limited`
result is visible without opening Models.

<p align="center">
  <img src="docs/images/runs.png" width="49%" alt="Runs with checks, diff and iterations">
  <img src="docs/images/plugins.png" width="49%" alt="Plugins with per-plugin settings">
</p>
<p align="center">
  <img src="docs/images/brief.png" width="49%" alt="Brief with the weekly archive">
  <img src="docs/images/memory.png" width="49%" alt="Memory search">
</p>

The first launch walks through setup (which agents are installed, what is
allowed, what the budget is); it can be run again from Settings or the Pulse
banner.

> The dashboard currently renders representative sample data. Wiring it to the
> running engine is the next step; the screens, state and persistence are real.

## Build and run the Qt UI

Requires CMake ≥ 3.21, a C++17 compiler, and Qt 6 with Core, Gui, Qml, Quick,
QuickControls2, Svg and Test. On Arch/Omarchy:

```bash
sudo pacman -S --needed cmake gcc qt6-base qt6-declarative qt6-svg
```

Configure, build and run:

```bash
cmake -S ui/omarchy-bot -B ui/omarchy-bot/build
cmake --build ui/omarchy-bot/build -j4
./ui/omarchy-bot/build/omarchy-bot-ui
```

Install it into the app launcher without packaging:

```bash
cmake --install ui/omarchy-bot/build --prefix ~/.local
```

That drops the binary in `~/.local/bin`, the desktop entry in
`~/.local/share/applications` and the icon in
`~/.local/share/icons/hicolor/scalable/apps`.

### UI tests

```bash
QT_QPA_PLATFORM=offscreen ./ui/omarchy-bot/build/omarchy_bot_ui_tests
# or
ctest --test-dir ui/omarchy-bot/build --output-on-failure
```

The tests load the real `Main.qml`, switch through every page and check that
the dashboard comes up.

### Where settings live

`~/.config/omarchy-bot/settings.json`. Set `OMARCHY_BOT_SETTINGS` to point at a
different file — useful for screenshots and for a throwaway profile.

### Keyboard

| Keys | Action |
| --- | --- |
| `Ctrl+N` | New chat |
| `Ctrl+1` … `Ctrl+8` | Crew, Plugins, Runs, Approvals, Pulse, Brief, Memory, Models |
| `Ctrl+,` | Settings |

## The core (Python)

`core/` is the headless half: the bounded experiment loop, agent adapters, the
worktree isolation layer, the verifier and the append-only responsibility
ledger. `omarchy_bot.py` is the entry point.

```bash
python3 -m pytest tests -q
```

A run looks like this: a failing test gets handed to Tier 1 in a fresh
worktree, the verifier runs the project's own command, and the loop either
escalates within `max_iterations` or reports the passing branch and diff —
always logging what happened to the ledger, and never touching your working
tree.

## Layout

```text
AGENTS.md              Rules for agents working in this repo
omarchy_bot.py         CLI entry point
core/                  Engine, adapters, isolation, verifier, ledger
tests/                 Core unit tests
ui/omarchy-bot/        Qt Quick dashboard (src/, share/, tests/)
ai_help/               PRD, MVP scope, architecture, phase roadmap
docs/design/           Canonical design document
docs/images/           Screenshots used by this README
```

## Roadmap

1. **Phase 1 — headless CLI.** Bounded, isolated, verified loops with 2–3
   adapters, a verifier and the ledger.
2. **Phase 2 — desktop dashboard.** The Qt Quick app in `ui/omarchy-bot`,
   talking to the core over a local API.
3. **Phase 3+ — more isolation and orchestration.** Containers, more adapters,
   fleet-level scheduling.

The authoritative documents are
[`ai_help/MVP.md`](ai_help/MVP.md) for the Phase 1 scope,
[`ai_help/ARCHITECTURE.md`](ai_help/ARCHITECTURE.md) for the module blueprint,
[`ai_help/PHASES.md`](ai_help/PHASES.md) for the roadmap and
[`docs/design/omarchy_bot.md`](docs/design/omarchy_bot.md) for the design in
full.
