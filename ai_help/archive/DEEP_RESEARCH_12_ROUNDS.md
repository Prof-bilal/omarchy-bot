# Omarchy-bot: 12-round deep research report

Checked: 2026-12-04

## Decision this research serves

Should Omarchy-bot become a user-owned, open-source continuity and coordination layer for existing AI agents, or is the idea already covered by agent runtimes, orchestration tools, hosted assistants, and manual workflows?

The research stays pre-product. It does not choose an MVP, architecture, implementation, or launch plan.

## Premise check

The premise that people want AI agents to work continuously is supported, but the premise that the feature set is new is false. Paperclip already describes bringing external agents together with goals, budgets, skills, permissions, routines, and history. Armada already coordinates existing coding CLIs across repositories. Hermes and OpenClaw already provide persistent personal-agent behavior. [SEEN — 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) [SEEN — 2026-12-04](https://github.com/jchristn/Armada) [SEEN — 2026-12-04](https://github.com/NousResearch/hermes-agent) [SEEN — 2026-12-04](https://github.com/openclaw/openclaw)

The defensible opportunity is therefore a hypothesis, not an established fact:

> Omarchy-bot preserves the meaning, policy, evidence standard, and outcome history of a user responsibility while replaceable agents perform the work.

## Executive answer

The research supports five conclusions with MEDIUM to HIGH confidence:

1. **The market is already crowded at the feature level.** Schedules, memory, skills, subagents, approvals, budgets, and terminal-agent coordination are available in open-source and commercial systems.
2. **The user problem is real but concentrated.** The best audience is people already coordinating multiple AI tools and recurring responsibilities, especially developers, operators, founders, researchers, and maintainers.
3. **Reliability over time is a larger problem than initial capability.** Long-horizon work compounds small step failures, loses context, and creates coordination errors.
4. **Trust requires bounded delegation.** Users accept useful execution more readily than unrestricted authority; approvals, reversibility, attribution, and least privilege matter.
5. **The strongest Omarchy hypothesis is responsibility continuity, not agent management.** It must be tested against Paperclip, Armada, shared memory, direct handoffs, and one integrated assistant.

The strongest counter-conclusion is that Omarchy may be unnecessary if users prefer one integrated provider or if existing orchestration plus shared memory preserves enough continuity.

---

## Round 1 — Open-source direct competitors

### Finding

The closest direct competitor is Paperclip. Its own README calls it an open-source orchestration app for teams of agents, supports external agents such as OpenClaw, Claude Code, Codex, Gemini CLI, Hermes, and others, and includes goals, budgets, governance, skills, routines, approvals, and activity history. [SEEN — 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)

Armada is the strongest coding-fleet competitor. It describes running the same CLIs users already use, adding isolation, queues, routing, quality gates, landing, retries, history, and approvals. [SEEN — 2026-12-04](https://github.com/jchristn/Armada)

Hermes and OpenClaw compete as complete personal-agent runtimes rather than neutral control planes. [SEEN — 2026-12-04](https://github.com/NousResearch/hermes-agent) [SEEN — 2026-12-04](https://github.com/openclaw/openclaw)

### Counter-evidence

Open-source repositories vary greatly in maturity, reliability, maintenance, and real usage. GitHub stars are not proof of active users or successful unattended operation. A longitudinal study of open-source agent frameworks explicitly warns that popularity signals obscure adoption and retention. [SEEN — 2026-12-04](https://arxiv.org/abs/2607.02453)

### Implication

Omarchy should not compete on “we manage agents.” It needs a narrower claim that existing projects do not clearly prove.

---

## Round 2 — Commercial and hosted competitors

### Finding

Hosted assistants are competing on convenience: persistent tasks, background execution, connected apps, cloud computers, memory, and approval flows. Microsoft’s public Cowork positioning and OpenAI’s Dots documentation were previously reviewed in this project’s research. [SEEN — 2026-12-04](https://learn.chatgpt.com/docs/dots) [SEEN — 2026-12-04](https://www.microsoft.com/en-us/copilot/features/cowork)

Hosted products can win because users do not need to install, secure, update, or connect multiple runtimes. This is an inference from the ownership boundary: hosted vendors own the model, runtime, identity, integrations, and user experience. [GUESS — 2026-12-04](https://learn.chatgpt.com/docs/dots)

### Counter-evidence

Hosted products create provider lock-in, cloud dependence, data concentration, and limited portability. Open-source users may prefer local execution and control even when setup is harder. This is a hypothesis, not measured willingness to switch.

### Implication

“Open source” alone is not enough. Omarchy must make user ownership materially useful through portability, inspectable state, and worker replacement.

---

## Round 3 — User problems and pain severity

### Finding

The recurring pain is not simply “I want more agents.” It is:

```text
work stops when a session ends
context must be re-explained
parallel results become overwhelming
agents duplicate work
users supervise stalled runs
costs and quotas are unclear
important changes are buried in noise
```

Armada’s own problem statement describes juggling branches and worktrees, babysitting sessions, losing track of what landed or failed, and rebuilding context between projects. [SEEN — 2026-12-04](https://github.com/jchristn/Armada)

The existence of a competitor’s detailed problem statement is evidence that this pain is recognized, but not proof of market size. [GUESS — 2026-12-04](https://github.com/jchristn/Armada)

### Counter-evidence

Many users may solve the problem with one assistant, a task manager, or scripts. The additional coordination layer can create another dashboard to monitor.

### Implication

The product must reduce supervision rather than increase agent visibility.

---

## Round 4 — Target user segments

### Finding

The strongest early audience is:

- developers using multiple coding agents;
- founders and operators with recurring cross-tool work;
- researchers tracking changing topics;
- open-source maintainers;
- technical consultants;
- people already using automation and local agents.

The UK AI Security Institute analyzed 177,436 public MCP tools and found that software development and IT accounted for 67% of published tools and 90% of downloads. [SEEN — 2026-12-04](https://www.aisi.gov.uk/blog/how-are-ai-agents-used-evidence-from-177000-ai-agent-tools?trk=article-ssr-frontend-pulse_little-text-block)

This is the strongest observed usage signal for technical workflows, not proof that developers want a neutral coordinator.

### Counter-evidence

The same AISI source shows tools also exist for finance, research, healthcare, education, and legal compliance. Omarchy could eventually span domains, but broad positioning may create trust and quality problems. [SEEN — 2026-12-04](https://www.aisi.gov.uk/blog/how-are-ai-agents-used-evidence-from-177000-ai-agent-tools?trk=article-ssr-frontend-pulse_little-text-block)

### Implication

Research should begin with multi-agent power users, not the general population.

---

## Round 5 — Recurring responsibility domains

### Finding

The most promising responsibility clusters are:

1. Research monitoring with source verification and change detection.
2. GitHub/project health: issues, CI, pull requests, documentation, and release blockers.
3. Founder/operator follow-through: customer follow-ups, reports, competitor monitoring, and action tracking.
4. Cross-tool commitment tracking across email, chat, files, and project systems.
5. Learning/career continuity with practice, feedback, and evidence of progress.

The AISI data suggests technical workflows dominate current agent tooling. [SEEN — 2026-12-04](https://www.aisi.gov.uk/blog/how-are-ai-agents-used-evidence-from-177000-ai-agent-tools?trk=public_post_comment-text-block)

### Counter-evidence

General assistants can already summarize, search, draft, and schedule. A daily digest or GitHub scan is not sufficiently differentiated. This is supported by direct overlap from Paperclip, Armada, Hermes, OpenHands, and hosted assistants. [SEEN — 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) [SEEN — 2026-12-04](https://github.com/jchristn/Armada)

### Implication

The valuable unit is a responsibility with a desired outcome, not an isolated task or notification.

---

## Round 6 — Workflow and agent reliability failures

### Finding

Long-horizon work is a serious reliability problem. A 2026 empirical study of nine models, four task families, five horizons, and 10,664 trajectories reports that success degraded sharply with step count, and argues for horizon-aware evaluation and reliability budgeting. [SEEN — 2026-12-04](https://arxiv.org/abs/2609.01660)

The paper reports that every tested model fell from near-perfect success to near-zero within sixteen steps on its agentic task. This is a single study and should not be treated as a universal production failure rate. [SEEN — 2026-12-04](https://arxiv.org/abs/2609.01660)

### Counter-evidence

Narrow, short-horizon coding and tool-use tasks can perform well. The study itself distinguishes production-length workflows from shorter benchmark horizons. [SEEN — 2026-12-04](https://arxiv.org/abs/2609.01660)

### Implication

Omarchy’s value may be reliability operations: checkpoints, recovery, outcome verification, stale-state detection, bounded retries, and clear escalation—not simply parallel execution.

---

## Round 7 — Trust, security, and privacy

### Finding

OWASP identifies prompt injection, tool abuse, data exfiltration, memory poisoning, goal hijacking, excessive autonomy, approval manipulation, and cascading multi-agent failures as distinct agent risks. [SEEN — 2026-12-04](https://cheatsheetseries.owasp.org/cheatsheets/AI_Agent_Security_Cheat_Sheet.html)

NIST argues that agents need identity, authentication, authorization, and accountability systems designed for agentic operation rather than simply reusing informal user credentials. [SEEN — 2026-12-04](https://www.nist.gov/blogs/cybersecurity-insights/design-tenets-agent-identity-management-systems)

### Counter-evidence

Least privilege, sandboxing, approval gates, allowlists, and audit logs reduce risk but do not eliminate prompt injection or incorrect decisions. More controls can also increase user friction and supervision burden. [SEEN — 2026-12-04](https://cheatsheetseries.owasp.org/cheatsheets/AI_Agent_Security_Cheat_Sheet.html)

### Implication

Trust should be part of Omarchy’s product identity:

```text
untrusted content never grants authority
subagents inherit narrower permissions
consequential actions require fresh approval
every action has an actor and evidence trail
memory is inspectable and revocable
```

---

## Round 8 — Cost and subscription economics

### Finding

The original “set a $5 cap” concept is only enforceable when the provider exposes reliable usage and control APIs. OpenAI’s documentation distinguishes ChatGPT subscription usage from API credits and says API credits do not increase ChatGPT or signed-in Codex usage limits. [SEEN — 2026-12-04](https://developers.openai.com/api/docs/guides/chatgpt-api-credits)

Paperclip’s public README explicitly warns that budget enforcement uses recorded spend and that usage reporting and in-flight work can delay a stop. [SEEN — 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md)

### Counter-evidence

Model routing, quotas, concurrency limits, token ceilings, and provider APIs can reduce spend. The cost layer can still be useful even when it cannot guarantee an exact total.

### Implication

Omarchy should distinguish:

- provider-enforced cost;
- estimated cost;
- quota usage;
- unknown cost;
- work that was accepted but cannot be canceled.

Never promise exact billing control over opaque consumer subscriptions.

---

## Round 9 — Open-source adoption and community signals

### Finding

Open-source agent activity is substantial, but star counts are noisy. The AISI found public MCP tools grew from approximately 5,000 to 177,000 over the measured period, while downloads rose from roughly 80,000 to 14 million. [SEEN — 2026-12-04](https://www.aisi.gov.uk/blog/how-are-ai-agents-used-evidence-from-177000-ai-agent-tools?trk=article-ssr-frontend-pulse_little-text-block)

The OECD describes agentic AI as emphasizing multi-agent coordination, task decomposition, sustained operation, and limited human oversight, while noting further progress is needed for trustworthy systems. [SEEN — 2026-12-04](https://www.oecd.org/content/dam/oecd/en/publications/reports/2026/02/the-agentic-ai-landscape-and-its-conceptual-foundations_a9d4b451/396cf758-en.pdf)

### Counter-evidence

Tool downloads do not prove retention, successful workflows, willingness to pay, or demand for Omarchy. The open-source ecosystem may be driven by experimentation rather than durable user need.

### Implication

Community traction can help distribution, but it is not validation. Retention, recurring use, and completed responsibilities matter more than stars.

---

## Round 10 — Differentiation and moat

### Finding

The following are weak moats because competitors already implement them:

- memory;
- skills;
- schedules;
- subagents;
- agent graphs;
- approvals;
- dashboards;
- budget alerts;
- terminal-agent adapters.

The strongest remaining hypothesis is **behavioral continuity under worker replacement**:

```text
same responsibility
+ same policy
+ same evidence standard
+ same unresolved decisions
+ same outcome definition
```

No reviewed source proves that this complete semantic continuity is already solved across arbitrary providers. This is absence-of-evidence, not proof of a market gap. [GUESS — 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) [GUESS — 2026-12-04](https://github.com/jchristn/Armada)

### Counter-evidence

Paperclip has portable organization packages, agent history, skills, and multi-harness coordination. Armada stores repository context and durable memory. Direct handoffs plus shared context may already be sufficient for some users. [SEEN — 2026-12-04](https://github.com/paperclipai/paperclip/blob/master/README.md) [SEEN — 2026-12-04](https://github.com/jchristn/Armada)

### Implication

The moat must be measured, not narrated.

---

## Round 11 — Legal and provider compatibility

### Finding

Omarchy cannot assume that a user’s existing subscription can be safely or contractually orchestrated by a third-party layer. OpenAI’s current Services Agreement is explicitly scoped by service and customer type, and its policies apply through the agreement and service-specific terms. [SEEN — 2026-12-04](https://openai.com/policies/services-agreement/)

OpenAI’s API documentation also separates API credits from ChatGPT/Codex usage limits. [SEEN — 2026-12-04](https://developers.openai.com/api/docs/guides/chatgpt-api-credits)

### Counter-evidence

User-operated local CLIs, official APIs, MCP servers, and documented integrations can provide legitimate integration paths. The legal answer depends on each provider, plan, credential flow, and usage pattern.

### Implication

Connectors need explicit compatibility labels:

```text
official API
documented local CLI
user-operated integration
terms unclear
unsupported
```

Do not build the business around credential forwarding, scraping, account sharing, or bypassing provider limits.

---

## Round 12 — Positioning and falsification tests

### Finding

The strongest positioning hypothesis is:

> **Omarchy-bot keeps important responsibilities moving across replaceable AI workers, preserves what “done” means, and asks for the user’s judgment only when consequences matter.**

This is stronger than “AI workforce,” “agent manager,” or “personal AI assistant” because it centers the user’s enduring responsibility rather than the machinery.

### Counter-evidence

The idea fails if:

1. users prefer one integrated provider;
2. direct handoff plus shared memory is good enough;
3. users do not experience worker-switching pain;
4. outcome verification does not reduce rework;
5. attention filtering creates another review obligation;
6. users will not grant a neutral coordinator cross-tool access;
7. Omarchy costs more attention than it saves.

### Highest-value falsification tests

#### Test A — Worker replacement

Agent A runs one responsibility for three cycles. Agent B replaces it. Introduce conflicting evidence and a new constraint. Measure semantic drift, duplicate work, policy violations, missed decisions, and user re-explanation time.

#### Test B — Outcome versus activity

Compare an ordinary completion log with a responsibility report that states what changed, what evidence supports progress, what is blocked, and what decision is needed. Measure user agreement, rework, and time to detect false success.

#### Test C — Attention burden

Compare raw alerts, ordinary summaries, and responsibility-aware change-only reports. Measure important events noticed per interruption and the amount of manual checking.

#### Test D — Coordination versus one assistant

Give users the same recurring responsibility using one integrated assistant, direct CLI automation, an existing orchestrator, and a neutral coordinator. Measure setup time, maintenance time, accepted outcomes, cost, and trust.

#### Test E — Cost truth

Run the same responsibility through transparent API usage and opaque subscription CLIs. Measure how accurately users understand spend, quota, unfinished work, and stop behavior.

---

## Synthesis

### What Omarchy-bot should not claim

- “We invented AI agents.”
- “We are the only agent scheduler.”
- “We support memory and skills.”
- “We connect every terminal agent.”
- “We guarantee a hard dollar cap across providers.”
- “We autonomously manage every domain.”

### What Omarchy-bot may be able to claim, if validated

- “Your responsibilities survive agent changes.”
- “Every recurring responsibility has a visible outcome contract.”
- “Agents can change without losing policy, evidence, or decisions.”
- “You supervise decisions, not agent machinery.”
- “Every result separates observed facts, inferences, actions, and uncertainty.”

### Current research verdict

Omarchy-bot remains a plausible idea, but not because of its feature list. The opportunity is a **user-owned responsibility continuity layer** around a fragmented and unreliable agent ecosystem.

Confidence in the opportunity: **MEDIUM-LOW**.

Confidence that the market has feature overlap: **HIGH**.

Confidence that long-running reliability, trust, and cost visibility are real problems: **HIGH**.

Confidence that users will pay for Omarchy specifically: **LOW; not established**.

---

## Claim ledger

| Claim | Opened source | Exact quote | Date | Confidence |
|---|---|---|---|---|
| Paperclip coordinates external agents and tracks organizational work | [Paperclip README](https://github.com/paperclipai/paperclip/blob/master/README.md) | “Bring your own agents, assign goals, and track work and costs from one dashboard.” | 2026-12-04 | HIGH |
| Paperclip already covers multiple agent-management primitives | [Paperclip README](https://github.com/paperclipai/paperclip/blob/master/README.md) | “org charts, budgets, governance, goal alignment, and agent coordination” | 2026-12-04 | HIGH |
| Armada addresses context loss and manual coordination | [Armada README](https://github.com/jchristn/Armada) | “babysit sessions, lose track of what landed and what failed, and rebuild context every time you switch projects” | 2026-12-04 | HIGH |
| Armada stores durable work state and memory | [Armada README](https://github.com/jchristn/Armada) | “Missions, voyages, logs, diffs, status changes, and landing results are stored” | 2026-12-04 | HIGH |
| Hermes is a substantial open-source project with cron/memory/tooling surfaces | [Hermes repository](https://github.com/NousResearch/hermes-agent) | “The agent that grows with you” | 2026-12-04 | MEDIUM; repository identity, not proof of successful use |
| Agent systems introduce memory, tool, autonomy, and cascading risks | [OWASP AI Agent Security](https://cheatsheetseries.owasp.org/cheatsheets/AI_Agent_Security_Cheat_Sheet.html) | “Memory Poisoning,” “Goal Hijacking,” “Excessive Autonomy,” and “Cascading Failures” | 2026-12-04 | HIGH |
| Agent security requires more than prompt filtering | [OWASP AI Agent Security](https://cheatsheetseries.owasp.org/cheatsheets/AI_Agent_Security_Cheat_Sheet.html) | “Tool Abuse & Privilege Escalation” and “High-Impact Action Abuse” | 2026-12-04 | HIGH |
| Long-horizon reliability degrades with step count | [How Fast Do Agents Rot?](https://arxiv.org/abs/2609.01660) | “Production deployments of large language model (LLM) agents remain unreliable on long, multi-step workflows” | 2026-12-04 | MEDIUM; one empirical study |
| Long-horizon evaluation needs reliability budgeting | [How Fast Do Agents Rot?](https://arxiv.org/abs/2609.01660) | “argue for horizon-aware evaluation and reliability budgeting in place of aggregate pass-rate metrics” | 2026-12-04 | MEDIUM |
| Human delegation preferences vary by domain | [What to Delegate, What to Preserve](https://arxiv.org/abs/2611.09730) | “Automation preferences varied substantially across domains.” | 2026-12-04 | MEDIUM; 289-person scenario survey |
| Users often prefer bounded autonomy | [What to Delegate, What to Preserve](https://arxiv.org/abs/2611.09730) | “a preference for bounded autonomy, with participants often favoring substantial AI execution while retaining human involvement, oversight, or final authority” | 2026-12-04 | MEDIUM |
| Agent tooling is concentrated in technical workflows | [AISI MCP analysis](https://www.aisi.gov.uk/blog/how-are-ai-agents-used-evidence-from-177000-ai-agent-tools?trk=article-ssr-frontend-pulse_little-text-block) | “Tools for software development and IT account for 67% of all published tools and 90% of downloads” | 2026-12-04 | MEDIUM; MCP ecosystem proxy |
| Agent tooling is moving from observation to action | [AISI MCP analysis](https://www.aisi.gov.uk/blog/how-are-ai-agents-used-evidence-from-177000-ai-agent-tools?trk=article-ssr-frontend-pulse-little-text-block) | “Action-enabling tools now represent the majority of use” | 2026-12-04 | MEDIUM |
| OECD sees coordination and sustained operation as central to agentic AI | [OECD agentic AI landscape](https://www.oecd.org/content/dam/oecd/en/publications/reports/2026/02/the-agentic-ai-landscape-and-its-conceptual-foundations_a9d4b451/396cf758-en.pdf) | “stronger emphasis on co-ordination among multiple agents, task decomposition and delegation, sustained operation over time” | 2026-12-04 | HIGH |
| ChatGPT subscription credits do not simply become API/Codex usage | [OpenAI API credits](https://developers.openai.com/api/docs/guides/chatgpt-api-credits) | “These API credits don’t increase your ChatGPT or signed-in Codex usage limits.” | 2026-12-04 | HIGH |
| Exact cost caps are difficult when usage is delayed or opaque | [Paperclip README](https://github.com/paperclipai/paperclip/blob/master/README.md) | “usage reporting and in-flight work can delay a stop” | 2026-12-04 | HIGH |
| Provider compatibility depends on service-specific terms | [OpenAI Services Agreement](https://openai.com/policies/services-agreement/) | “OpenAI Policies” include “Service-Specific Terms” and “Usage Policies” | 2026-12-04 | HIGH |
| Cross-provider responsibility continuity is a possible moat | [Paperclip](https://github.com/paperclipai/paperclip/blob/master/README.md), [Armada](https://github.com/jchristn/Armada) | No reviewed page explicitly proves preservation of complete responsibility semantics across arbitrary worker replacement. | 2026-12-04 | LOW; absence-of-evidence hypothesis |

## Evidence correction

A previously discovered arXiv synthesis, “Beyond the Leaderboard,” is **withdrawn by its authors** because of fundamental dataset errors. It was not used as support for the conclusions above. [SEEN — 2026-12-04](https://arxiv.org/abs/2607.05775)

## Research limits

No user interviews, install tests, repository benchmarks, private data, fake sign-ups, or willingness-to-pay experiments were performed. Search-result snippets were used for discovery but key conclusions in this report rely on opened sources. The main unresolved risks are actual user retention, willingness to pay, and whether direct handoff plus shared memory already solves responsibility continuity well enough.
