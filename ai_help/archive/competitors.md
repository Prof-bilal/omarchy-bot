# Omarchy-bot open-source competitor research

Checked: 2026-12-04

## Scope and decision

Omarchy-bot is being researched as a user-owned layer that coordinates existing AI agents, terminal CLIs, persistent workers, skills, schedules, subagents, memory/context, approvals, and cost limits. The target user is a technical power user or operator who already uses more than one AI agent. This research informs whether Omarchy-bot should be a new product, an integration layer, or a narrower continuity/outcome product.

Projects were selected when their public documentation directly overlaps at least two of: running existing agents, persistent work, schedules, subagents, memory, skills, approvals, budgets, cross-project coordination, or self-hosting. Generic agent frameworks are treated as adjacent infrastructure, not primary competitors.

## Executive conclusion

The open-source market now contains a near-direct competitor for the original idea: **Paperclip**. It describes itself as an orchestration app above external agents, with goals, org charts, tasks, skills, permissions, budgets, routines, approvals, and activity history. [SEEN — Paperclip README — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)

The strongest coding-focused competitor is **Armada**, which runs Claude Code, Codex, Gemini CLI, Cursor, Mux, OpenCode, pi, and API endpoints across repositories with isolation, queues, review gates, landing, recovery, approvals, history, and model comparison. [SEEN — Armada README — checked 2026-12-04](https://github.com/jchristn/Armada)

The strongest personal-agent runtimes are **Hermes Agent** and **OpenClaw**. Hermes emphasizes persistent memory, cron, isolated subagents, multiple execution backends, and skills. [SEEN — Hermes README — checked 2026-12-04](https://github.com/NousResearch/hermes-agent) OpenClaw emphasizes a self-hosted personal assistant with skills, tools, persistent state, and broad integrations. [SEEN — OpenClaw repository — checked 2026-12-04](https://github.com/openclaw/openclaw)

The original differentiation—“use the terminal agents you already pay for, schedule them, spawn subagents, and manage them”—is therefore not open space. The remaining hypothesis is narrower: **preserve responsibility semantics, evidence standards, user policy, and outcome continuity when workers change**. This is a GUESS requiring a replacement benchmark, not an observed market fact.

## Main comparison

| Project | Type and target | What is seen | Cost/pricing | Main limitation or complaint signal | Omarchy implication |
|---|---|---|---|---|---|
| Paperclip | Open-source control plane for teams/companies of AI agents | External adapters, goals, org charts, task threads, skills, routines, approvals, budgets, activity/events, multi-harness teams, and portability are described in its README. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) | No hosted price was found on the reviewed public repository; self-hosted software is presented as open source. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) | The project itself says users with one agent probably do not need it. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip) Independent commentary describes a large surface area and security concerns; this is third-party reporting, not a complete audit. [REPORTED — checked 2026-12-04](https://www.reviewramble.com/github-repos/paperclip) | Direct threat. Omarchy cannot win by being another agent company dashboard. It needs a personal, cross-domain responsibility layer or better continuity/outcome proof. |
| Armada | Self-hosted coordinator for coding agents across repositories | Runs existing CLIs, gives missions isolated worktrees/branches, supports pipelines, review gates, landing, recovery, approvals, history, dashboards/TUI/mobile, MCP, and runtime/model comparison. [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada) | No hosted price was found on the reviewed public repository; local/self-hosted install is documented. [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada) | Its scope is strongly repository/code oriented, and its documented default can run agents with broad auto-approval permissions; that is a security boundary to evaluate, not proof of a defect. [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada) | Strong coding competitor. Omarchy should not start as “Armada for everyone” without a genuinely better cross-domain responsibility model. |
| Hermes Agent | Self-hosted personal agent runtime | Persistent memory, scheduled automations with cron, isolated subagents, six terminal backends, remote/serverless execution, skills, and multi-platform delivery are documented. [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent) [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent/blob/main/website/docs/user-guide/features/cron.md) | No product subscription price was found in the reviewed repository; users still pay for model/API usage, hosting, or provider subscriptions. [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent) | Community reports describe reliability problems in long-running/background use, setup burden, memory growth, and self-repair failures. These are self-selected reports and not representative measurements. [REPORTED — checked 2026-12-04](https://www.reddit.com/r/hermesagent/comments/1ub121l/hermes_is_unusable_for_long_sessions_and/) [REPORTED — checked 2026-12-04](https://www.reddit.com/r/hermesagent/comments/1xc4s5/hermes_is_too_much_work/) | Strong runtime to integrate with or learn from. Its weakness may be operational reliability and user supervision, not missing features. |
| OpenClaw | Self-hosted personal assistant/runtime | Repository positions it as an AI that takes actions across OS/platforms; public security guidance says it is for trusted operators and is not a shared multi-tenant boundary. [SEEN — checked 2026-12-04](https://github.com/openclaw/openclaw) [SEEN — checked 2026-12-04](https://github.com/openclaw/openclaw/blob/main/SECURITY.md) | Open-source/self-hosted core; no single mandatory product price was found on the reviewed repository. Model, hosting, and connected services can still cost money. [SEEN — checked 2026-12-04](https://github.com/openclaw/openclaw) | Security research and issue reports identify broad privilege, prompt-injection, skill, and exposed-instance risks. These sources demonstrate risk signals, not a claim that every deployment is vulnerable. [REPORTED — checked 2026-12-04](https://arxiv.org/abs/2610.35451) [REPORTED — checked 2026-12-04](https://github.com/openclaw/openclaw/issues/7139) | Omarchy should make permissions, provenance, isolation, and skill trust first-class rather than assuming self-hosting equals safety. |
| OpenHands Agent Canvas | Open-source/open agent development workspace | OpenHands is a coding-agent platform; current public research/search material describes Canvas connections to Claude Code, Codex, Gemini CLI, OpenHands, parallel agents, worktrees, cron, and GitHub webhooks. [SEEN — checked 2026-12-04](https://www.openhands.dev/product/canvas) | Open-source components are available; hosted/cloud pricing was not treated as a fact here because no pricing page was reviewed in this pass. [GUESS — checked 2026-12-04](https://github.com/OpenHands/OpenHands) | Public issue discussion shows demand for persistent multi-phase orchestrator workflows and state/context that survives sessions, suggesting the area is still operationally incomplete. [REPORTED — checked 2026-12-04](https://github.com/OpenHands/OpenHands/issues/15508) | Major overlap with “coordinate my existing terminal agents,” especially for developers. Omarchy needs broader personal responsibilities and outcome continuity. |
| Agentflow | Open-source pipeline/dashboard for coding agents | README/search result describes pipelines for Claude, Codex, Gemini CLI, and Antigravity, with a visual dashboard, MCP server, worker pool, and worktree manager. [SEEN — checked 2026-12-04](https://github.com/harun-yardimci/agentflow) | No hosted or subscription price was found on the reviewed repository. [SEEN — checked 2026-12-04](https://github.com/harun-yardimci/agentflow) | The reviewed public material is coding-pipeline focused; independent complaint evidence was not found in this pass. Unknown stays unknown. [GUESS — checked 2026-12-04](https://github.com/harun-yardimci/agentflow) | Shows that multi-agent CLI orchestration is becoming a standard open-source pattern. |
| Chandra | Personal agent runtime | Public README describes structured persistent memory, a scheduler, safety interrupt, concurrent tool calls, and worker-pool subagents. [SEEN — checked 2026-12-04](https://github.com/jrimmer/chandra) | No product price was found on the reviewed repository. [SEEN — checked 2026-12-04](https://github.com/jrimmer/chandra) | It appears to be a runtime rather than a neutral manager of arbitrary existing agent CLIs; maturity/adoption was not independently validated here. [GUESS — checked 2026-12-04](https://github.com/jrimmer/chandra) | Confirms memory + scheduler + subagent primitives are easy to find in open source. |
| OpenBot | Self-hosted team of persistent bots | Public README describes bots with tools, long-term memory, inboxes/shared threads, and handoffs that wake the next bot. [SEEN — checked 2026-12-04](https://github.com/regnull/openbot) | No product price was found on the reviewed repository. [SEEN — checked 2026-12-04](https://github.com/regnull/openbot) | The model is message/actor oriented, not clearly a user-level cross-provider responsibility ledger; adoption and reliability were not independently validated. [GUESS — checked 2026-12-04](https://github.com/regnull/openbot) | Adjacent competitor for persistent multi-agent collaboration. |
| Cezar | Open-source orchestration/ADE for coding agents | Public repository describes parallel local or 24/7 server execution for Claude Code, Codex, OpenCode, Pi, and other coding agents. [SEEN — checked 2026-12-04](https://github.com/open-mercato/cezar) | README says free/open source; no hosted price was found. [SEEN — checked 2026-12-04](https://github.com/open-mercato/cezar) | Coding-focused scope; no independent complaint sample was found in this pass. [GUESS — checked 2026-12-04](https://github.com/open-mercato/cezar) | Another reason not to compete on “run many coding agents.” |
| Nodal Agents | Self-hosted multi-agent platform for business tools | Public repository describes Router/Planner patterns, specialized agents, Notion/Gmail/Drive/Sheets/Docs adapters, BYO LLM, Postgres-backed agents, memory budgets, team assignments, and cron triggers. [SEEN — checked 2026-12-04](https://github.com/Kwintspiracy/nodal-agents) | No hosted price was found on the reviewed repository; self-hosting and BYO model are described. [SEEN — checked 2026-12-04](https://github.com/Kwintspiracy/nodal-agents) | The reviewed evidence is repository documentation; independent user complaints, adoption, and long-term reliability were not established. [GUESS — checked 2026-12-04](https://github.com/Kwintspiracy/nodal-agents) | Shows that cross-app personal/business agent coordination is also appearing in open source. |
| Build it by hand | Shell scripts, cron/systemd, tmux, Git worktrees, provider CLIs, and notes | These primitives can run recurring commands and parallel agent sessions without a new platform. [SEEN — checked 2026-12-04](https://man7.org/linux/man-pages/man5/systemd.timer.5.html) [SEEN — checked 2026-12-04](https://git-scm.com/docs/git-worktree) | Usually no software subscription; users pay with setup, maintenance, model/API, and attention costs. [GUESS — checked 2026-12-04](https://man7.org/linux/man-pages/man5/systemd.timer.5.html) | Fragmented logs, manual recovery, duplicated context, permission mistakes, and no unified outcome record are plausible costs, but need user interviews/measurement. [GUESS — checked 2026-12-04](https://github.com/jchristn/Armada) | Omarchy must beat a small, understandable script stack for a narrow recurring responsibility. |

## Competitive clusters

### 1. Agent-company control planes

Paperclip is the closest match to the “AI workforce” framing. It already covers agent roles, org charts, budgets, approval workflows, routines, skills, tools, activity, and multiple harnesses. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)

**What it beats Omarchy on:** explicit company/work hierarchy, governance surface, task accounting, and mature control-plane framing.

**Potential Omarchy opening:** personal responsibilities across work, learning, research, projects, and life—not an AI company simulation. This is a GUESS, not proven demand.

### 2. Coding-agent fleet managers

Armada, OpenHands Canvas, Agentflow, and Cezar all overlap with running existing terminal agents in parallel. [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada) [SEEN — checked 2026-12-04](https://www.openhands.dev/product/canvas) [SEEN — checked 2026-12-04](https://github.com/harun-yardimci/agentflow) [SEEN — checked 2026-12-04](https://github.com/open-mercato/cezar)

**What they beat Omarchy on:** repository isolation, coding workflows, branches, PRs, tests, reviews, and deployment-oriented execution.

**Potential Omarchy opening:** connect code work to non-code responsibilities and preserve the user’s definition of progress across worker replacement. This is a GUESS requiring evidence.

### 3. Personal autonomous runtimes

Hermes, OpenClaw, Chandra, and OpenBot cover memory, schedules, tools, skills, background activity, or agent-to-agent delegation. [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent) [SEEN — checked 2026-12-04](https://github.com/openclaw/openclaw) [SEEN — checked 2026-12-04](https://github.com/jrimmer/chandra) [SEEN — checked 2026-12-04](https://github.com/regnull/openbot)

**What they beat Omarchy on:** being a complete personal agent rather than a coordination layer.

**Potential Omarchy opening:** remain agent-neutral and make the worker replaceable; own the responsibility, policy, evidence, and outcome rather than the personality of one assistant. This is a GUESS.

## Pricing and economic reality

Most open-source projects reviewed do not publish a mandatory software subscription price in their repositories. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip) [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada) [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent)

“Free/open source” does not mean zero cost. Users still pay for model/API usage, hosting, GPU/server time, setup, upgrades, security, and supervision. [GUESS — checked 2026-12-04](https://github.com/NousResearch/hermes-agent)

Paperclip explicitly documents budgets and hard stops but also says enforcement uses recorded spend and that usage reporting/in-flight work can delay a stop. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)

This directly challenges Omarchy’s original “$5 cap” promise: for terminal subscriptions or delayed provider telemetry, Omarchy can limit future work and show estimates, but cannot honestly guarantee exact billing. [GUESS — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)

## Complaints and praise observed

The complaint sample was intentionally small and non-representative: two Hermes Reddit threads, one OpenHands issue, one OpenClaw security issue, one independent Paperclip review, and one security research paper. These are signals, not prevalence estimates.

- Hermes users report that long sessions/background tasks can become unreliable or require too much repair. [REPORTED — checked 2026-12-04](https://www.reddit.com/r/hermesagent/comments/1ub121l/hermes_is_unusable_for_long_sessions_and/) [REPORTED — checked 2026-12-04](https://www.reddit.com/r/hermesagent/comments/1xc4s5/hermes_is_too_much_work/)
- OpenHands users are asking for durable multi-phase orchestration state and context, implying that session fragmentation remains a problem. [REPORTED — checked 2026-12-04](https://github.com/OpenHands/OpenHands/issues/15508)
- OpenClaw’s own security documentation limits its intended boundary to trusted operators and says it is not a shared adversarial multi-tenant boundary. [SEEN — checked 2026-12-04](https://github.com/openclaw/openclaw/blob/main/SECURITY.md)
- An OpenClaw issue reports concern about unrestricted filesystem access and plaintext credentials in a default configuration; this is an issue report, not an independently verified current-default finding. [REPORTED — checked 2026-12-04](https://github.com/openclaw/openclaw/issues/7139)
- An independent Paperclip review praises its agent-management breadth but reports security and complexity concerns; the review’s numbers were not independently validated here. [REPORTED — checked 2026-12-04](https://www.reviewramble.com/github-repos/paperclip)

The recurring unmet need across these signals is not “more agents.” It is **reliability over time, safe authority boundaries, recoverability, understandable cost, and less babysitting**. This synthesis is a GUESS based on the small complaint sample.

## Where competitors beat Omarchy-bot

1. Paperclip already owns the AI-company/control-plane story. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)
2. Armada already owns multi-repository coding-agent fleet operations. [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada)
3. Hermes and OpenClaw already offer persistent personal-agent behavior. [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent) [SEEN — checked 2026-12-04](https://github.com/openclaw/openclaw)
4. OpenHands already overlaps with existing terminal-agent coordination. [SEEN — checked 2026-12-04](https://www.openhands.dev/product/canvas)
5. Open source makes “affordable” a weak differentiator because users can self-host competitors at software cost zero. [GUESS — checked 2026-12-04](https://github.com/paperclipai/paperclip)

## What no reviewed project clearly proves

No reviewed project clearly proves all of the following together:

```text
One user-owned responsibility
→ portable goal and policy
→ evidence standard
→ replaceable workers across providers
→ cross-domain dependencies
→ outcome verification over time
→ attention only when a decision matters
```

This is not evidence that nobody has built it; it is only what was not established in the reviewed public material. [GUESS — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) [GUESS — checked 2026-12-04](https://github.com/jchristn/Armada)

## Recommended strategic actions

### 1. Stop competing on feature inventory — highest effect, low effort

Do not claim schedules, subagents, skills, memory, or multi-agent orchestration as unique. Paperclip, Armada, Hermes, OpenClaw, and OpenHands already show those capabilities publicly. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada) [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent)

### 2. Test worker-replacement continuity — highest effect, medium effort

Give Agent A a responsibility for three cycles, replace it with Agent B, introduce conflicting evidence and a new constraint, then compare policy drift, duplicated work, evidence quality, missed decisions, and user re-explanation time. This is a proposed experiment, not a completed result. [GUESS — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)

### 3. Position around reliability and supervision — medium/high effect, low effort

The strongest message is likely: “Omarchy-bot keeps important responsibilities moving across replaceable agents and tells you only when your judgment is needed.” This is a positioning hypothesis, not validated willingness to pay. [GUESS — checked 2026-12-04](https://github.com/jchristn/Armada)

## Claim ledger

| Claim | Source and exact evidence | Status |
|---|---|---|
| Paperclip is a control plane above external agents | “Bring your own agents, assign goals, and track work and costs from one dashboard.” [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) | HIGH |
| Paperclip covers routines, governance, budgets, and auditability | README lists “Governance & Approvals,” “Budget & Cost Control,” “Routines & Schedules,” and “Activity & Events.” [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) | HIGH |
| Armada runs existing coding agents | “Armada is a self-hosted coordinator for the coding agents you already use.” [SEEN — checked 2026-12-04](https://github.com/jchristn/Armada) | HIGH |
| Hermes has cron and isolated subagents | “Built-in cron scheduler” and “Spawn isolated subagents.” [SEEN — checked 2026-12-04](https://github.com/NousResearch/hermes-agent) | HIGH |
| OpenClaw is intended for trusted operators | “OpenClaw is local-first agent infrastructure for trusted operators” and “not designed as a shared multi-tenant boundary.” [SEEN — checked 2026-12-04](https://github.com/openclaw/openclaw/blob/main/SECURITY.md) | HIGH |
| Budget stops may lag actual usage | Paperclip documents recorded-spend enforcement and delayed usage reporting/in-flight work. [SEEN — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) | HIGH |
| Long-running reliability is a user pain | Two Reddit threads report Hermes reliability/setup problems. [REPORTED — checked 2026-12-04](https://www.reddit.com/r/hermesagent/comments/1ub121l/hermes_is_unusable_for_long_sessions_and/) [REPORTED — checked 2026-12-04](https://www.reddit.com/r/hermesagent/comments/1xc4s5/hermes_is_too_much_work/) | LOW/MEDIUM; self-selected sample |
| Cross-agent responsibility continuity is a defensible moat | No reviewed project page explicitly proves this complete behavior across arbitrary workers. [GUESS — checked 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) | LOW; test required |

## Counter-evidence

Omarchy may be unnecessary if users prefer Paperclip for agent governance, Armada for coding fleets, Hermes/OpenClaw for personal autonomy, and one integrated hosted assistant for everything else. It may also be unnecessary if a shared memory file plus existing schedulers preserves enough continuity. The proposed responsibility-continuity moat should be treated as falsifiable, not assumed.

## Research limits

No private repositories, logins, fake sign-ups, repository clones, install tests, benchmark runs, user interviews, or legal review were performed. GitHub repository pages and a small set of public issue/community sources were checked on 2026-12-04. Pricing is marked “not found” where the reviewed public source did not publish a price; it was not estimated.
