# Omarchy-bot — Proactive Bot Layer (Research Report v3)

> **The thesis:** today's agents wait for instructions. Omarchy-bot runs a **local loop that notices**:
> it reads the fingerprints your work already leaves on this machine — commits, files, notes, shell,
> window focus, chats with the bots — builds a picture of what you're building and thinking about, then
> **weekly** produces a verified brief you didn't ask for: ideas worth testing, weaknesses in the
> current project, and a way to tell the world about it.
>
> The department crew from v2 still exists — but as **hands**, not the product. The loop is the product.
>
> Status: research only. No code written.

---

## 1. The loop

```
        (always on, zero LLM)                    (nightly)                (weekly)
 observe ──────────────► remember ──────────► reflect ──────────► hypothesise
    │                       │                     │                    │
    │  Hyprland focus       │  event log          │  themes,           │  3–5 ideas,
    │  git, files, shell    │  SQLite + FTS       │  open questions,   │  each with a
    │  notes, clipboard*    │  per-source,        │  momentum, gaps    │  cheapest test
    │  browser*, mail*      │  forgettable        │                    │
    ▼                       ▼                     ▼                    ▼
  nothing leaves the machine ──────────────────────────────► verifier ──► brief ──► you
                                                              (evidence,  (Monday)   approve
                                                               prior art,            ↓
                                                               feasibility)      crew executes
```

\* opt-in sources, section 3.

**Proposal-first autonomy.** Bots may think, research, prototype and prepare without being asked. They
may not send, publish, pay or delete without you. That single line is what makes "works without my
instructions" safe.

---

## 2. What "capture my thinking" actually means

Not surveillance, and not a screen recorder. Your work already leaves traces within arm's reach of the
runtime:

| Source | Signal | How | Default |
| --- | --- | --- | --- |
| Hyprland event socket | which project you're in, focus switches, workspace | `socket2` events | on |
| Git | commits, branches, diff size, file churn, TODOs added | `git log`, `git diff` | on |
| Project files | files touched, edit bursts, new directories | `inotify` on watched roots | on |
| Shell | commands run, failures, repeated commands (pain signals) | atuin / zsh history | on |
| Notes | markdown vault deltas, headings, questions you write down | file watcher | on (path you choose) |
| Bot conversations | what you asked, what you rejected, what you approved | existing ledger | on |
| Clipboard | copied snippets, error messages | poll + redact | **off** |
| Browser history | docs read, repos starred, searches | read-only SQLite copy | **off** |
| Mail / calendar | commitments, deadlines | connector | **off** |
| Voice | spoken notes | local `whisper` | **off** |

Events are normalised to a small record — `{ts, source, project, kind, summary, ref}` — stored in
**local SQLite with FTS5**. Secrets are redacted at ingest (tokens, `.env` values, keys) and never
summarised into the log. Nothing is uploaded; there is no account.

**Themes** come out of reflection: each active project gets a card with its current goal, open
questions, recent momentum, what's blocked, and what you seem to be learning. That card — not a
transcript — is what bots reason over, so it stays cheap and quotable.

---

## 3. What the bots do with it (the proactive functions)

These replace role-as-job with **function in the loop**. Each is a small bot with its own manifest.

| Function | Bot | Runs | Produces |
| --- | --- | --- | --- |
| Notice | **Observer** | continuous, zero LLM | normalised events |
| Remember | **Archivist** | continuous | theme cards, retention, "forget this" |
| Reflect | **Cartographer** | nightly | momentum, gaps, open questions, stale projects |
| Imagine | **Hypothesist** | weekly | 3–5 ideas, each with observation + hypothesis + cheapest test |
| Verify | **Researcher** | weekly | prior art, competitors, papers, demand evidence, links |
| Challenge | **Critic** | weekly | red-team: why it's a bad idea, duplicates, "so what?" |
| Prove | **Prototyper** | on demand | the cheapest artifact: script, spike, mock, landing page, 30s demo |
| Strengthen | **Auditor / Testwright / Scribe** | weekly | the current project made stronger (tests, docs, benchmark, fixes) |
| Tell | **Storyteller** | weekly | a post, demo script, README polish, changelog — drafts only |
| Execute | department crew (v2) | approved work | branches, designs, videos, outreach drafts |
| Govern | **pc-Handler** | continuous | machine health, resource limits for heavy jobs |

The v2 departments (engineering, design, research, product, growth, media, ops) remain the execution
layer. Nothing above replaces them; it decides *what* they should be pointed at.

---

## 4. Verification for ideas (the hard part)

Code has `pytest`. Ideas don't. Without a real gate the loop degenerates into generic AI suggestions,
which is the failure mode everyone already has.

**Three gates, all evidence-bearing:**

1. **Evidence gate** — the idea must cite what triggered it (commit, file, note, repeated command,
   rejected proposal) *and* external prior art found by Researcher. No citation, no idea.
2. **Feasibility gate** — the cheapest test must fit a budget: ≤ N hours of bot time, ≤ $Y of quota,
   and a named owner (which bot executes it). "Build a startup" fails here; "spike a 200-line parser
   and benchmark it on your repo" passes.
3. **Worth gate** — alignment with your stated goals, pre-registered kill criteria, and a Critic pass.
   The Critic writes the strongest objection *before* the Prototyper spends anything.

**Scorecard** (0–5 each, weights configurable): groundedness · novelty · fit with goals · test cost ·
blast radius. Anything below the threshold never reaches the brief.

**Pre-registration:** the success criteria are written into the idea file *before* the experiment, and
the experiment's artifact checks are what decide pass/fail. This is the same rule as the code verifier —
never trust the bot's own "it went well".

**Honesty about the market:** you can verify prior art, demand signals, prototype function and expert
critique locally. You cannot fake traction. The brief says "evidence", never "validated market".

---

## 5. The weekly brief (the ritual)

Monday morning, one screen, max 3–5 items. Each item:

```
IDEA · a local diff-reviewer for your own PRs
trigger   you re-read the same 3 files across 4 commits (links)
prior art 2 projects, 1 inactive (links)
test      spike 300 lines, run on your last 10 PRs, measure false positives
cost      ~25 min, free tier
critic    "you already have this in CI; the delta is UI, not detection"
verdict   TEST / KILL / WATCH
```

Plus two sections you asked for explicitly:
- **Strengthen** — 2–3 concrete improvements to what you're already building (missing tests on the
  module you touched most, docs drift, benchmark absent, dependency risk).
- **Tell** — one story worth telling this week, drafted from the actual work (post, demo script,
  changelog), never invented.

And a **kill list**: what died and why, so the same weak idea doesn't come back in three weeks.

**Feedback is the training signal:** accept / reject / snooze, with a one-line reason. Ranking is simple
weights over the scorecard and your history, not a fine-tuned model. Rejected ideas are blocked from
re-proposal for 90 days unless new evidence appears.

**Quiet mode:** ideas per week, capture sources, and "don't interrupt me before X" are settings, not
promises. An empty brief is acceptable and should be common.

---

## 6. Privacy and consent

- Local only. No account, no telemetry, no uploads. The event log is a file you can open, grep, and delete.
- Per-source toggles, sensible defaults (clipboard/browser/mail off), visible capture indicator.
- **Retention:** raw events 14 days by default, theme cards 6 months, briefs forever until deleted.
- **Forget:** delete a project, a day, a source, or a single event; the Archivist rewrites themes without it.
- **Redaction at ingest** is not optional — tokens, keys, `.env` values and passwords never enter the log.
- Everything a bot proposes is attributable: "this idea exists because of these five events".

---

## 7. UI consequences

The landing page is **Pulse**, not Chat and not a task board:

1. **Pulse** — today's themes, what the machine noticed, what's running, the next brief countdown.
2. **Brief** — the weekly page above; items expand into evidence, scorecard, test plan, artifacts.
3. **Ideas** — pipeline: new → verifying → prototyping → test → accepted / killed, with kill reasons.
4. **Memory** — themes, sources, retention, "forget" controls, what was captured today.
5. **Crew** — the department bots, grouped, animated avatars, run now / pause.
6. **Inbox** — approvals by consequence class (merge / send / publish / spend).
7. **Chat** — still there, opened from a theme or a bot, not the front door.

Avatar states gain two: `dreaming` (idle reflection, closed eyes, floating dots) and `inspired`
(badge with a spark, holds until the brief is read).

---

## 8. Roadmap impact

The wedge is now smaller and stranger than a task dashboard — and that is good:

- **A — Observer:** Hyprland/git/files/shell watchers → normalised event log, redaction, retention,
  per-source toggles. Zero LLM, zero side effects, runs on `systemd --user`.
- **B — Memory + Pulse UI:** themes, "what it knows", forget controls, the first screen that makes the
  capture legible.
- **C — First brief:** Cartographer + Hypothesist + Critic, weekly timer, 3 ideas with evidence and a
  test plan. Still no execution. This is the moment the product exists.
- **D — Verify:** Researcher with prior-art search, scorecard, kill list, feedback ranking.
- **E — Prove:** Prototyper + artifact checks per domain (code branch, mock, script, doc).
- **F — Strengthen/Tell:** wire Auditor/Testwright/Scribe/Storyteller to the themes.
- **G — Execute:** the v2 department crew for approved work; approvals inbox.
- **H — Power:** manifests, skills, plugins, permissions, resource classes.

`PHASES.md` still reflects the old chat-first plan and needs the re-cut once you pick the wedge.

---

## 9. Open questions

1. **Wedge** — start at A (capture + Pulse), or go straight to C (weekly brief on git + notes only)?
2. **Reflection model** — run the weekly reflection on a free tier, or on your best subscription? It is
   the single most quality-sensitive call in the loop.
2. **Idea budget** — is 3–5/week right, or do you want a daily one-liner plus a Monday deep brief?
3. **Prototype autonomy** — may the Prototyper write code in a worktree without asking, or is every
   spike approved first?
4. **Capture depth** — notes + git + shell is conservative and useful; is browser history acceptable to
   you, given it is the strongest signal for "what am I researching"?
