# Native Omarchy Dashboard — Chat + Settings (Implementation Plan)

> Goal: a **zero-Electron** desktop UI for Omarchy-bot, built the way Omarchy apps are built
> (C++ + Qt Quick/QML + CMake, like Quiver): a Grok-style **dashboard** that follows the Omarchy
> theme live and opens from the app launcher.
>
> This file is the UI design + contract. **Live status and sequencing live in `PHASES.md`** —
> Phase 1 there is the dashboard work.
>
> **No bar widget, no Quickshell plugin.** This supersedes the bar-widget direction in
> `NATIVE_OMARCHY_UI.md`; the `pc-Handler` bot-crew concept there still stands, its UI entry point does not.

---

## 1. Decisions up front

| Question | Decision | Why |
| --- | --- | --- |
| App shell | **Standalone Qt Quick app** in `ui/omarchy-bot/` (`omarchy-bot-ui`) | Full window without a compositor plugin; theme, motion and i18n under our control |
| Reference | **Quiver** (`~/Quiver/quive`): `Theme` watcher, `Backend` QObject, `Main.qml`, offscreen tests | Proven Omarchy-app conventions already on this machine |
| Layout | Sidebar (new chat, recent sessions, status, settings) + chat pane + settings page | Grok/ChatGPT dashboard rhythm |
| UI ↔ core transport | C++ `Backend` spawns `omarchy-bot chat` via `QProcess`, parses **NDJSON** lines | No daemon for MVP; one code path for CLI and GUI; survives a crashed CLI |
| Settings storage | `~/.config/omarchy-bot/settings.json`, written atomically by the app | Single source of truth; the CLI reads the same file (headless-first rule) |
| Theme | Follow Omarchy by default; `Dark`/`Light` pin a neutral local palette | Themes are single-mode; inverting one would be wrong |
| Chat history | One JSONL per session in `~/.local/state/omarchy-bot/sessions/` | Same append-only discipline as the ledger |

**Out of scope:** n8n node canvas (Phase 2b), multi-bot crew view, voice, attachments, cloud sync.

---

## 2. Layout

Window 1180 × 760 (min 900 × 560). Sidebar 252 fixed; the rest is the page area.

```
┌──────────────┬────────────────────────────────────────────────────┐
│ ● Omarchy Bot│  Why does test_user_login fail?   claude·sonnet-4 ⚙ │
│ ┌──────────┐ │  Bounded, verified, isolated                       │
│ │ ＋ New   │ ├────────────────────────────────────────────────────┤
│ └──────────┘ │                    ┌ you ───────────────────────┐   │
│ RECENT       │                    │ Why does test_user_login…  │   │
│  Fixture… 2h │                    └────────────────────────────┘   │
│  Rate…    5h │  ● It is a fixture-ordering bug. conftest.py…      │
│  Worktree 1d │    ┌─────────────────────────────┐                 │
│  pc-Hand… 2d │    │ $ pytest -q      Copy       │                 │
│              │    │ 3 passed, 1 failed          │                 │
│              │    └─────────────────────────────┘                 │
│              │                     ● ● ●                          │
│              ├────────────────────────────────────────────────────┤
│ ● pc-Han idle│  ┌──────────────────────────────────┐  ┌───┐       │
│ ⚙ Settings   │  │ Ask anything…                 ↑  │  └───┘       │
└──────────────┴────────────────────────────────────────────────────┘
```

Settings replaces the page area (header keeps the back affordance): agent picker with tier badge,
model chips, appearance segmented control, text-size stepper, behavior toggles, data paths, about.

The n8n cue is kept as the **tool/run card** (rounded card, monospace, copy) so the later node canvas
can reuse the same vocabulary.

---

## 3. Files

Implemented in Step 0:

```
ui/omarchy-bot/
├── CMakeLists.txt              # omarchy-bot-ui + omarchy_bot_core + offscreen tests
├── src/
│   ├── main.cpp                # Material style, Theme context property, OMARCHY_LOOK_* support
│   ├── theme.h / theme.cpp     # live Omarchy palette, light/dark, Hyprland radius
│   ├── Main.qml                # window, palette override, sidebar, page switch, mock models
│   ├── ChatPage.qml            # header, model chip + picker, message list, composer, typing dots
│   ├── SettingsPage.qml        # model/agent, appearance, behavior, data, about
│   ├── components/
│   │   ├── MessageRow.qml      # user bubble | assistant dot + prose
│   │   ├── CodeCard.qml        # monospace block + copy
│   │   └── TypingDots.qml
│   └── resources.qrc
├── share/omarchy-bot-ui.desktop
├── share/omarchy-bot-ui.svg
└── tests/ui_tests.cpp          # theme parsing + window loads/pages switch, offscreen
```

Next steps add `src/backend.{h,cpp}` (chat + settings) and `src/chatmodel.{h,cpp}`.

---

## 4. Backend

### 4.1 `omarchy-bot chat` (Python, Step 1)

```bash
omarchy-bot chat --session s-01 --agent claude --model sonnet-4 --message "why does this fail?"
```

stdout, one event per line:

```json
{"type":"start","session":"s-01","agent":"claude","model":"sonnet-4"}
{"type":"delta","text":"It's a fixture-ordering bug"}
{"type":"done","exit_code":0,"rate_limited":false}
{"type":"error","message":"claude not found on PATH"}
```

`delta` is optional per agent; until a CLI streams, emit `start` → (`done` + one `delta`). The UI path
does not change later. `--no-stream` prints a single `{"type":"reply", ...}` for scripts and tests.

- `core/chat.py`: `ChatSession` (load/append JSONL, trim replay to `context_turns`), `PromptComposer`
  (CLI agents are stateless one-shots), `parse_reply(agent, stdout)` per adapter with **raw-stdout
  fallback** so an unknown JSON shape never drops the answer.
- Reuse `AgentAdapter.run()` and its `rate_limited` detection; reflect state into `status.json`.

### 4.2 `Backend` (C++, Step 2)

- `Q_PROPERTY` chat model + `Q_INVOKABLE void send(QString)`, `stop()`, `newSession()`, `loadSession()`.
- `QProcess` with `readyReadStandardOutput` → split on `\n` → `QJsonDocument` → append/update model.
- Settings: read/write `settings.json` atomically (`QSaveFile`), emit `settingsChanged`.
- Agent availability via `QStandardPaths::findExecutable` (mirrors `omarchy-bot agents --json`).

### 4.3 Model flags

```python
AgentAdapter("claude", 2, [...], model_flag="--model", models=["sonnet-4", "opus-4"])
AgentAdapter("codex", 2, [...], model_flag="-m", models=["gpt-5-codex", "o4-mini"])
AgentAdapter("opencode", 1, [...], model_flag="-m", models=["opencode/grok-code"])
```

Known-good suggestions only; free-text stays allowed so a CLI update cannot break the picker.

`settings.json`:

```json
{
  "chat": { "agent": "claude", "model": "sonnet-4", "context_turns": 12, "enter_to_send": true },
  "ui":   { "appearance": "follow", "font_scale": 1.0, "show_typing": true, "auto_scroll": true },
  "session": { "last": "s-01" }
}
```

---

## 5. Implementation order

**Step 0 — dashboard shell (done)**
Window, sidebar, chat page with mock conversation, settings page, live Omarchy theme + override,
composer that appends locally, offscreen test suite. Done when `cmake --build build` and the test
binary pass — they do (4/4).

**Step 1 — chat contract (½–1 day)**
`core/chat.py`, `omarchy-bot chat`, `--no-stream`; `tests/test_chat.py` covering prompt composition,
per-agent reply parsing from fixture JSON, rate-limit path, session append/trim.
Done when `pytest -q` passes and a real call round-trips through `claude`/`opencode`.

**Step 2 — wire the UI (1–1.5 days)**
`Backend` + `ChatModel`; replace `ListModel` in `Main.qml`; typing dots driven by `start`/`done`;
inline rate-limit and error rows; stop button kills the process; auto-scroll respects the user.
Done when a real reply renders and code fences become copyable cards.

**Step 3 — settings persistence (1 day)**
`settings.json` load/save in `Backend`; model chip and settings page write the same store; availability
badges grey out missing CLIs; `omarchy-bot settings get|set` shares the file.
Done when a change survives an app restart and is visible from the CLI.

**Step 4 — polish (½ day)**
Session list from disk, delete/rename, empty state prompts, light-palette pass, `OMARCHY_LOOK_SCREENSHOT`
captures for review, packaging (`omarchy-pkgs` PKGBUILD) if wanted.

Total: ~3–3.5 days of focused work after Step 0.

---

## 6. Verification

```bash
cmake -S ui/omarchy-bot -B ui/omarchy-bot/build && cmake --build ui/omarchy-bot/build -j4
QT_QPA_PLATFORM=offscreen ui/omarchy-bot/build/omarchy_bot_ui_tests
python3 -m pytest -q
```

Visual check while the session runs:

```bash
OMARCHY_LOOK_SCREENSHOT=/tmp/bot.png OMARCHY_LOOK_SIZE=1180x760 ui/omarchy-bot/build/omarchy-bot-ui
# or: omarchy agent look app ui/omarchy-bot/build/omarchy-bot-ui
```

Add a **markup-safety regression**: an agent reply containing `<img src="https://example.invalid/x">`
must render as literal text; every `Text` fed by the core keeps `textFormat: Text.PlainText`.

---

## 7. Open questions

1. **Scope of chat** — general assistant, or always repo-scoped? Repo-scoped needs a project picker and
   `--repo` on `chat`.
2. **Streaming** — okay to ship with typing dots + full reply first, then add `claude --output-format
   stream-json` parsing?
3. **Light mode** — accept the built-in neutral light palette, or author a real Omarchy light theme and
   have the toggle select it?
4. **Packaging** — `cmake --install --prefix ~/.local` for now, or a PKGBUILD in `omarchy-pkgs` from the
   start?
