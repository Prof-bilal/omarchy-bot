# Omarchy-bot: competitor research and product shape

Research date: 2026-12-03

## Decision

Decide whether Omarchy-bot should be built as a personal AI workforce manager that coordinates existing terminal agents, persistent user-created agents, scheduled routines, event triggers, subagents, skills, memory, permissions, and budgets.

## Premise check

The premise is directionally correct but the feature list is no longer unique. OpenAI Dots, Hermes Agent, Claude Code, GitHub Agentic Workflows, and agent harnesses already provide overlapping combinations of persistent work, scheduling, memory, delegation, GitHub automation, or multi-agent orchestration.

The defensible idea is therefore not “an AI that schedules tasks” or “an AI that spawns subagents.” The defensible idea is a local-first, provider-neutral control plane that manages the agents a user already owns and makes them work together as a personal workforce.

## Sub-questions

1. Which products already provide persistent personal-agent behavior?
2. Which products already provide scheduling, memory, delegation, and orchestration?
3. Which products already automate GitHub maintenance?
4. What can Omarchy-bot own that is not just another agent harness?
5. What is the smallest credible MVP and what claims must be avoided?

## Competitor map

### Personal-agent products

OpenAI Dots is the closest conceptual competitor. It offers an always-on agent with its own cloud computer, memory, connected apps, recurring work, follow-ups, and subagent delegation. Its advantage is convenience and a polished personal-assistant experience. Its limitation for Omarchy-bot's audience is that it is an OpenAI-owned environment rather than a neutral manager for the user's installed terminal agents.

### Local/open agent runtimes

Hermes Agent is a serious adjacent competitor. It already advertises persistent memory, cron scheduling, isolated subagents, skills, multiple terminal backends, messaging gateways, and local or remote execution. This invalidates “we have memory, schedules, and subagents” as a unique position.

### Terminal coding agents

Claude Code, Codex CLI, Gemini CLI, and OpenHands own the execution loop: reading files, running commands, editing repositories, and using tools. Claude Code already supports parallel agents, custom agents, scheduled tasks, hooks, MCP, and CI workflows. Omarchy-bot should treat these as backends and workers rather than trying to replace their execution engines.

### Agent frameworks and orchestration

LangChain Deep Agents, OpenHands SDK, Claude managed agents, and similar tools provide planning, context management, delegation, model choice, and multi-agent workflows. They are primarily developer infrastructure. Omarchy-bot should be simpler and more personal: a user-facing workforce manager with a durable registry of agents, routines, permissions, and outcomes.

### GitHub automation

GitHub itself now provides AI issue intake and Agentic Workflows. These can triage issues, label priority, detect duplicates, investigate CI failures, produce daily reports, and open pull requests. A GitHub Manager is therefore a useful first workflow but not a unique product category. Omarchy-bot's differentiation would be that the same manager can combine GitHub with the user's local agents, projects, calendar, files, and personal routines.

## Recommended positioning

> Omarchy-bot is the local-first control plane for your AI workforce. Create agents in plain language, connect the terminal agents and tools you already use, schedule recurring work, let bounded subagents collaborate, and review every action from one place.

Target user:

> Technical power users who already have multiple AI tools but have no reliable way to coordinate them into persistent daily work.

Do not initially target everyone who wants a chatbot. The strongest early user already understands terminal agents, GitHub, automation, and provider credentials.

## Differentiation wedge

Omarchy-bot should own five things:

1. **Agent registry** — every user-created worker has a purpose, schedule, tools, memory, limits, and status.
2. **Backend neutrality** — a worker can use Codex, Claude Code, Gemini CLI, OpenHands, a local model, a script, or an API adapter.
3. **Routine-to-workflow conversion** — natural language becomes a durable plan with triggers, subtasks, outputs, and approvals.
4. **Personal operations graph** — goals, projects, repositories, files, schedules, and preferences connect across agents.
5. **Trust ledger** — show what ran, which backend ran it, what it accessed, what it changed, why it escalated, and what remains uncertain.

The product is not a new model. It is the layer above models and terminal agents.

## Signature workflow

```text
Create a GitHub Manager.

Every morning:
- scan my repositories for new issues, pull requests, and failed CI
- spawn separate workers for triage, duplicate detection, and CI diagnosis
- ask a stronger worker to synthesize a report
- create labels or comments only after approval
- send me one concise report
```

Omarchy-bot should compile that request into:

- an agent definition;
- a schedule or event trigger;
- subagent roles;
- allowed repositories;
- tool permissions;
- output destination;
- approval rules;
- budget and concurrency limits;
- an audit trail.

## MVP

1. Linux-first local daemon and CLI.
2. `omarchy setup` to detect installed agents without reading secret values.
3. `omarchy agent create "..."` for natural-language agent creation.
4. `omarchy run`, `omarchy schedule`, `omarchy pause`, and `omarchy approve`.
5. Two backend adapters initially.
6. One durable local agent registry and append-only run ledger.
7. Bounded subagents with depth, count, timeout, and workspace limits.
8. One flagship workflow: GitHub Manager or Daily Researcher.
9. Read-only mode by default; approval required for writes.
10. Activity view showing every run, child task, tool, result, and failure.

## Architecture boundary

```text
User request
  -> scheduler/event watcher
  -> policy and permission engine
  -> planner/router
  -> agent adapter
  -> isolated process/worktree
  -> child-agent supervisor
  -> result synthesizer
  -> audit ledger and notification
```

The first version should not build a new inference engine, a universal agent protocol, a marketplace, or a full cloud platform.

## Budget boundary

Use two states:

- `enforced`: direct provider/API usage is visible and request limits are controllable.
- `best_effort`: opaque subscription CLI; Omarchy-bot can limit processes and future work but cannot guarantee exact provider billing.

Never report unknown usage as zero. Reserve budget before spawning parallel workers. Make maximum depth and concurrency part of the budget policy.

## Safety boundary

- Never scan the whole PC by default.
- Do not pass the full environment to agents.
- Use explicit repository and directory allowlists.
- Keep GitHub workflows read-only until approved.
- Treat issue bodies, PR descriptions, web pages, and files as untrusted input.
- Require approval for comments, merges, deletion, publishing, purchases, or external messages.
- Make pause, cancel, and revoke controls independent from the agent.

## Falsifiable validation

Run three tests with 10 to 15 target users:

1. Can a user create a useful daily agent in under five minutes?
2. Does the GitHub Manager or Daily Researcher remove at least one recurring manual workflow per user per week?
3. Do users trust the activity ledger enough to leave the agent running unattended?

Kill the idea or narrow it if users mainly want a single-agent chatbot, if setup requires manual configuration, or if existing tools already solve the workflow with less friction.

## Claim ledger

| Claim | Opened source | Exact quote | Date | Confidence |
|---|---|---|---|---|
| Dots are always-on personal agents | [OpenAI Dots](https://openai.com/index/introducing-dots/) | “always-on agents built to handle everything” | 2026-09-29 | HIGH |
| Dots retain notes and context | [Tasks and memory](https://learn.chatgpt.com/docs/dots/tasks-and-memory) | “It also keeps its own notes about preferences, decisions, and ongoing work.” | current | HIGH |
| Dots can delegate to parallel background agents | [Tasks and memory](https://learn.chatgpt.com/docs/dots/tasks-and-memory) | “It can also divide work among background agents that run in parallel” | current | HIGH |
| Dots support scheduled recurring work and event monitoring | [Tasks and memory](https://learn.chatgpt.com/docs/dots/tasks-and-memory) | “Specify a time or a supported event that should trigger work.” | current | HIGH |
| Dots have separate stop, pause, and schedule controls | [Controls](https://learn.chatgpt.com/docs/dots/controls) | “Pausing your dot, stopping a delegated task, and canceling a schedule have different effects” | current | HIGH |
| Hermes has persistent memory, schedules, and subagents | [Hermes Agent](https://github.com/NousResearch/hermes-agent) | “Scheduled automations” and “Spawn isolated subagents” | current | HIGH |
| Hermes supports multiple execution backends | [Hermes Agent](https://github.com/NousResearch/hermes-agent) | “Six built-in terminal backends” | current | HIGH |
| Hermes supports nested delegation | [Hermes delegation](https://github.com/NousResearch/hermes-agent/blob/main/website/docs/user-guide/features/delegation.md) | “children (depth 1) may spawn leaf grandchildren (depth 2)” | current | HIGH |
| Hermes already combines tools, memory, delegation, and cron | [Hermes tools](https://github.com/NousResearch/hermes-agent/blob/main/website/docs/user-guide/features/tools.md) | “memory, delegation, scheduled tasks, and more” | current | HIGH |
| GitHub provides AI issue triage | [GitHub issue triage](https://docs.github.com/en/issues/tracking-your-work-with-issues/administering-issues/triaging-an-issue-with-ai) | “automate the triage process for new issues” | current | HIGH |
| GitHub Agentic Workflows can run repository assistants | [GitHub Agentic Workflows](https://github.github.com/gh-aw/) | “A repository assistant that triages issues, fixes bugs and proposes improvements.” | current | HIGH |
| GitHub workflows include daily reports | [GitHub Agentic Workflows](https://github.github.com/gh-aw/) | “A daily report of what happened in your repository” | current | HIGH |
| GitHub recommends safe outputs and review for triage writes | [Automated issue triage](https://github.github.com/gh-aw/gallery/ai-issue-triage/) | “Start with advisory reports and configure human review” | current | HIGH |
| Claude Code supports custom and parallel agents | [Claude Code overview](https://code.claude.com/docs/en/overview) | “Spawn multiple Claude Code agents” | current | HIGH |
| Claude Code supports recurring tasks | [Claude Code overview](https://code.claude.com/docs/en/overview) | “Run Claude on a schedule to automate work that repeats” | current | HIGH |
| Claude supports workflows with many agents | [Claude orchestration](https://platform.claude.com/docs/en/managed-agents/multiagent-orchestration) | “The agent writes a workflow: a program that runs many agents in phases” | current | HIGH |
| LangChain Deep Agents handles long-running orchestration | [Deep Agents](https://www.langchain.com/deep-agents) | “planning, context management, and multi-agent orchestration” | current | HIGH |
| LangChain supports persistent knowledge and isolated subagents | [Deep Agents](https://www.langchain.com/deep-agents) | “Persist knowledge across sessions” | current | HIGH |
| OpenHands supports local model servers | [OpenHands local LLMs](https://github.com/OpenHands/docs/blob/main/openhands/usage/llms/local-llms.mdx) | “Connect OpenHands to local LLM servers” | current | HIGH |
| OpenHands positions itself as model-agnostic and security-aware | [OpenHands SDK paper](https://arxiv.org/abs/2511.03690) | “model-agnostic multi-LLM routing” | 2026 | MEDIUM |
| Anthropic limits subscription use to ordinary individual use | [Claude legal and compliance](https://code.claude.com/docs/en/legal-and-compliance) | “Advertised usage limits ... assume ordinary, individual usage” | current | HIGH |

## Counter-evidence

The strongest counterargument is that Omarchy-bot may be a thin wrapper. Hermes already looks close to a local personal agent runtime, while Dots already provides the polished always-on personal-agent experience. GitHub also directly provides repository automation. Omarchy-bot should proceed only if it proves that cross-backend coordination, local ownership, and a unified agent registry solve a problem users cannot solve comfortably with one existing product.

## Conclusion

Build Omarchy-bot as a **local-first AI workforce manager**, beginning with a cross-agent GitHub Manager or Daily Researcher. Make “agent portability + routine compilation + trust ledger” the wedge. Avoid claiming novelty for memory, schedules, skills, or subagents individually; the market already has them.
