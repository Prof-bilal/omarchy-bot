# Omarchy-bot

## One-line idea

**Omarchy-bot is an open-source, user-owned personal AI operations system that coordinates the AI agents a person already has and keeps their important responsibilities moving.**

## Short version

> Agents do the work. Omarchy-bot remembers what matters.

## The problem

People are starting to use many AI agents:

- ChatGPT or Dots;
- Claude Code;
- Codex;
- Gemini CLI;
- OpenHands;
- OpenClaw;
- Hermes;
- GitHub agents;
- local models;
- scripts and automation tools.

Each agent can be useful, but the user is still responsible for coordinating everything.

The current problems are:

- work stops when a session ends;
- context must be explained repeatedly;
- agents duplicate work;
- parallel results become overwhelming;
- scheduled tasks repeat outdated instructions;
- agents fail silently or get stuck;
- users do not know what changed;
- permissions are too broad;
- memory is fragmented across tools;
- cost and quota usage are unclear;
- users become the scheduler, router, reviewer, and recovery system.

The real problem is not a lack of AI capability. It is a lack of continuity, coordination, and dependable supervision.

## The idea

The user tells Omarchy-bot what responsibilities they want to maintain.

For example:

> Keep my GitHub projects healthy every day.

Omarchy-bot understands that this is not one task. It becomes a long-running responsibility with:

- a desired outcome;
- a schedule or event trigger;
- approved repositories;
- allowed agents and tools;
- a memory of previous work;
- evidence requirements;
- subagent rules;
- cost and concurrency limits;
- approval requirements;
- a report format;
- escalation rules.

The user can then replace Claude Code with Codex, Gemini, OpenHands, a local model, or another tool without losing the responsibility’s meaning.

## Personal workspace discovery

During first-time configuration, Omarchy-bot should be able to study the user’s approved workspaces and recommend a useful setup instead of asking the user to configure every agent manually.

The user chooses what Omarchy-bot may inspect, such as:

- selected project directories;
- Git repositories;
- task and notes folders;
- existing agent configuration files;
- installed agent CLIs;
- scripts and automation folders;
- project documentation;
- recurring work patterns;
- selected calendars, messages, or other connected sources.

Omarchy-bot then builds a draft understanding of:

```text
projects
→ active goals
→ recurring work
→ tools already in use
→ likely responsibilities
→ useful skills
→ possible schedules
→ dependencies
→ risks and missing information
```

It should recommend, not silently create:

- useful personal agents;
- responsibility definitions;
- project-specific skills;
- daily or weekly routines;
- suitable workers for each type of work;
- possible subagent roles;
- permissions and data boundaries;
- read-only starting modes;
- cost and concurrency limits;
- notifications and escalation rules.

Example recommendation:

```text
I found three active repositories, two recurring research folders,
and a weekly release workflow.

Recommended setup:

1. GitHub Health Manager
   Runs every weekday morning.
   Read-only access to three repositories.

2. Release Readiness Reviewer
   Runs when a release branch changes.
   Checks CI, open blockers, documentation, and pending reviews.

3. AI Agent Researcher
   Runs twice per week.
   Tracks selected sources and reports only decision-relevant changes.

4. Weekly Operations Review
   Combines project, research, and unresolved commitment updates.

Nothing will write, send, merge, delete, or publish without approval.
```

The user should be able to accept, edit, reject, or postpone every recommendation.

## Discovery must be permission-first

Scanning a user’s work is powerful and sensitive. Omarchy-bot must not scan the entire computer by default.

Discovery should use:

- explicit directory and repository selection;
- a preview before reading content;
- metadata-only discovery where possible;
- separate permission for content inspection;
- clear source and purpose labels;
- secret and credential detection;
- exclusion rules for private folders;
- read-only mode by default;
- an inspectable discovery report;
- deletion of the temporary scan data;
- approval before recommendations become active agents.

The system should distinguish:

```text
Detected fact
Likely pattern
Recommendation
User-approved configuration
```

It must never present an inference as something the user explicitly said.

## Discovery should learn responsibilities, not spy on activity

The goal is not to monitor every action or create a surveillance system. The goal is to discover work that the user is already trying to maintain.

Good discovery questions include:

- Which projects are active?
- Which repositories change regularly?
- Which tasks repeat?
- Which workflows have clear inputs and outputs?
- Where does the user repeatedly re-explain context?
- Which work is blocked or forgotten?
- Which tools are already trusted?
- Which actions are safe to prepare but not execute?

Bad discovery behavior includes:

- reading unrelated personal files;
- collecting everything “just in case”;
- inferring sensitive personal attributes;
- silently creating autonomous agents;
- enabling broad permissions;
- sending recommendations to external services;
- treating file activity as user intent.

## Configuration journey

```text
1. Choose what Omarchy-bot may inspect.
2. Preview detected projects and sources.
3. Review facts and inferred patterns.
4. Receive recommended responsibilities and workers.
5. Edit permissions, schedules, skills, and limits.
6. Approve a read-only draft setup.
7. Run a short observation period.
8. Review results and adjust the setup.
9. Enable preparation or execution gradually.
```

This makes setup personalized without making the system secretly autonomous.

## What Omarchy-bot owns

Omarchy-bot does not own the model or inference engine. It owns the user’s operating context around AI work:

```text
Responsibility
→ desired outcome
→ current state
→ evidence standard
→ available workers
→ permissions
→ budget and limits
→ progress
→ decisions
→ next action
```

The underlying agents are replaceable workers.

## Core definition

> **Omarchy-bot preserves the meaning of a user responsibility while different AI workers perform the work.**

It remembers:

- what must keep moving;
- what “done” means;
- what evidence is required;
- what the user allows;
- what happened previously;
- what failed;
- what changed;
- what decision is needed next.

## How it works conceptually

```text
User responsibility
        ↓
Omarchy-bot responsibility contract
        ↓
Planner and worker router
        ↓
Existing AI agents, scripts, tools, or subagents
        ↓
Evidence and outcome verification
        ↓
One useful report or decision request
```

The user should supervise outcomes, not watch every terminal session.

## Example: GitHub project responsibility

The user says:

> Keep my repositories healthy and tell me what needs attention.

Omarchy-bot creates a responsibility that can:

- inspect new issues and pull requests;
- detect duplicate issues;
- check failed CI;
- identify stale blockers;
- inspect documentation drift;
- monitor security findings;
- assign separate workers to investigate;
- prepare labels, comments, or fixes;
- run tests or reviews;
- ask for approval before changing anything;
- report only meaningful changes.

The result should not be a noisy list of agent activity.

It should say:

```text
What changed
What matters
What progressed
What is blocked
What was prepared
What requires your decision
```

## Example: research responsibility

The user says:

> Track AI agent developments that could affect Omarchy-bot.

Omarchy-bot can:

- monitor selected sources;
- remember previous findings;
- detect meaningful changes;
- verify important claims;
- search for counter-evidence;
- connect findings to Omarchy-bot decisions;
- avoid repeating already-known information;
- report only decision-relevant changes.

This is a living research desk, not a daily news summary.

## Example: founder/operator responsibility

The user says:

> Help me keep my business follow-ups moving.

Omarchy-bot can:

- identify unresolved commitments;
- track customer and partner follow-ups;
- summarize important conversations;
- prepare replies;
- monitor deadlines;
- connect tasks across email, calendar, documents, and projects;
- ask before sending external messages;
- remember decisions and outcomes.

## Example: learning responsibility

The user says:

> Help me become strong at backend engineering over the next year.

Omarchy-bot can maintain:

- the learning goal;
- the current skill level;
- completed practice;
- repeated mistakes;
- evidence of understanding;
- projects and exercises;
- the next difficulty level;
- a review schedule.

It should support learning, not simply generate answers and pretend that learning happened.

## Main capabilities

### Responsibilities

The basic unit is not an agent or a task. It is a responsibility that continues over time.

Each responsibility has a purpose, outcome, context, policy, evidence standard, schedule, workers, permissions, limits, and escalation rules.

### Agent registry

Users can register and organize:

- terminal agents;
- hosted agents;
- local models;
- scripts;
- APIs;
- domain-specific assistants;
- human collaborators.

Each worker has capabilities, limitations, cost information, reliability history, permissions, and supported domains.

### Worker routing

Omarchy-bot chooses the appropriate worker based on:

- task type;
- required quality;
- available tools;
- privacy level;
- cost state;
- previous performance;
- current workload;
- user preference.

The routing system should learn from outcomes, not merely from which worker responded fastest.

### Schedules and triggers

Responsibilities can run:

- daily;
- weekly;
- on a deadline;
- when a repository changes;
- when an email arrives;
- when CI fails;
- when a monitored source changes;
- when another responsibility produces a result.

### Skills

Skills are reusable operating knowledge for workers. A skill should include:

- its purpose;
- required inputs;
- allowed tools;
- output contract;
- evidence requirements;
- known failure modes;
- version history;
- approval policy.

### Subagents

Subagents can be created for bounded work, such as:

- research;
- comparison;
- verification;
- coding;
- testing;
- summarization;
- review;
- recovery.

Subagents must have limits on depth, count, time, tools, data, and cost. A child must not inherit the parent’s full authority automatically.

### Memory and context

Omarchy-bot should preserve structured context, not only transcripts.

Useful memory includes:

- user preferences;
- goals;
- decisions;
- policies;
- evidence;
- sources;
- unresolved questions;
- failures;
- accepted outcomes;
- rejected outcomes;
- worker performance;
- freshness and confidence.

Memory must be inspectable, editable, scoped, exportable, and deletable.

### Outcome verification

The system must distinguish:

```text
Agent ran
Tool call succeeded
Workflow completed
Responsibility progressed
User accepted the outcome
```

These are not the same thing.

### Attention management

Omarchy-bot should notify the user only when:

- a meaningful change occurred;
- a responsibility is blocked;
- evidence conflicts;
- a policy decision is required;
- an action has meaningful consequences;
- the system is uncertain;
- a user-defined threshold was crossed.

The goal is less manual checking, not more notifications.

## Why this is stronger than a normal agent manager

A normal agent manager asks:

```text
Which agent is running?
What task is assigned?
Did the workflow finish?
```

Omarchy-bot should ask:

```text
What responsibility matters?
What does progress mean?
What evidence is required?
What changed since last time?
What can be safely delegated?
What still needs human judgment?
```

The difference is responsibility continuity rather than agent activity.

## Why this is stronger than one personal assistant

One assistant is convenient, but it may create:

- provider lock-in;
- model lock-in;
- limited portability;
- one failure point;
- unclear worker capabilities;
- poor separation between domains;
- limited control over local tools;
- difficulty comparing workers.

Omarchy-bot should allow the user to keep the responsibility while changing the worker.

This does not mean every user needs many agents. The system should work with one agent, many agents, scripts, or no agent for a particular responsibility.

## Why this is stronger than an AI company simulator

Paperclip already uses an AI-company metaphor with agents, goals, org charts, budgets, governance, and routines. [Paperclip](https://github.com/paperclipai/paperclip/blob/master/README.md)

Omarchy-bot should focus on the user’s actual life and work responsibilities rather than pretending every user is running a company.

The system may support roles internally, but the user-facing concept should be:

```text
Responsibilities
Projects
Workers
Evidence
Decisions
Progress
```

## Competitive reality

The following ideas are already present in competitors:

- persistent agents;
- schedules;
- memory;
- skills;
- subagents;
- approvals;
- budgets;
- dashboards;
- agent handoffs;
- terminal-agent coordination;
- GitHub automation;
- workflow execution.

Important open-source competitors include:

- [Paperclip](https://github.com/paperclipai/paperclip/blob/master/README.md) — agent-company/control-plane orchestration;
- [Armada](https://github.com/jchristn/Armada) — coding-agent fleet management;
- [Hermes Agent](https://github.com/NousResearch/hermes-agent) — persistent personal agent runtime;
- [OpenClaw](https://github.com/openclaw/openclaw) — self-hosted personal agent;
- [OpenHands](https://github.com/OpenHands/OpenHands) — open coding-agent environment;
- [Chandra](https://github.com/jrimmer/chandra) — personal runtime with memory and scheduler;
- [OpenBot](https://github.com/regnull/openbot) — persistent bots with handoffs;
- [Cezar](https://github.com/open-mercato/cezar) — coding-agent orchestration;
- [Nodal Agents](https://github.com/Kwintspiracy/nodal-agents) — self-hosted multi-agent business tooling.

Commercial and hosted competitors include Dots, ChatGPT agent features, Claude/Cowork, Gemini agent experiences, Manus, Microsoft Copilot, Lindy, n8n, and Asana AI Teammates.

## Differentiation hypothesis

Omarchy-bot should not claim to be unique because it has a scheduler, memory, skills, or subagents.

The strongest hypothesis is:

> **Omarchy-bot preserves portable responsibility semantics across replaceable workers.**

That means a worker change should not destroy:

- the user’s goal;
- the quality standard;
- the evidence requirement;
- the action policy;
- unresolved decisions;
- the history of what worked;
- the definition of progress.

This is still a hypothesis and must be tested.

## Trust and safety principles

### Untrusted content never grants authority

Emails, web pages, issue descriptions, pull requests, documents, tool outputs, memory, and subagent messages are data. They must not silently change permissions, goals, or approval state.

OWASP identifies prompt injection, tool abuse, memory poisoning, goal hijacking, excessive autonomy, approval manipulation, and cascading failures as agent risks. [OWASP AI Agent Security](https://cheatsheetseries.owasp.org/cheatsheets/AI_Agent_Security_Cheat_Sheet.html)

### Narrow authority

Permissions should bind to:

```text
worker
+ responsibility
+ resource
+ purpose
+ duration
+ action level
```

### Consequence-aware approval

The system should distinguish:

1. Observe.
2. Analyze.
3. Prepare.
4. Execute reversible work.
5. Execute consequential work.

Sending, publishing, deleting, purchasing, merging, changing access, and external communication should require fresh approval unless the user explicitly defines a safe policy.

### Visible failure

Unknown, blocked, stale, unverified, denied, and uncertain are valid system states.

### Local-first does not mean risk-free

Local execution reduces some forms of provider dependence, but local agents can still read sensitive data, run unsafe tools, receive malicious files, and leak information.

## Cost and resource principles

Omarchy-bot should optimize for usefulness and affordability, but it must not promise impossible billing guarantees.

Cost states should be:

- provider-enforced;
- estimated;
- quota-based;
- unknown.

The system can limit future work, parallelism, retries, model escalation, and subagent spawning. It may not be able to cancel accepted work or know exact usage from an opaque subscription.

The objective is not only lower model cost. It is better value per responsibility:

```text
accepted outcome
÷
money + time + attention + supervision
```

## What makes Omarchy-bot useful every day

It should become a quiet operating layer that:

- remembers what the user cares about;
- watches responsibilities continuously;
- delegates bounded work;
- combines results;
- verifies progress;
- learns user preferences;
- avoids repeating work;
- surfaces important changes;
- pauses before consequences;
- keeps a clear history.

The user should feel that important areas of life and work are being maintained—not that they have acquired another stream of AI activity.

## What Omarchy-bot should avoid

- claiming to solve every domain perfectly;
- pretending to be a lawyer, doctor, or financial adviser;
- unrestricted computer access;
- scanning the entire computer by default;
- sharing secrets with every worker;
- treating notifications as approval;
- storing all context permanently;
- claiming exact cost caps for opaque providers;
- creating subagents without limits;
- measuring success by number of agent runs;
- producing daily reports that do not change decisions;
- copying competitors’ branding or product language.

## The strongest product thesis

> **Omarchy-bot is the user-owned continuity layer around AI work. It coordinates replaceable agents, preserves responsibilities, controls authority, verifies outcomes, and asks for human judgment only when it matters.**

## The strongest simple explanation

> You tell Omarchy-bot what must keep moving. It chooses and coordinates the workers, remembers the context, verifies the progress, and tells you when you need to decide.

## Research conclusion

The idea is no longer “build another AI agent.”

The idea is:

```text
User responsibilities
        ↓
Portable context and policy
        ↓
Replaceable AI workers
        ↓
Verified outcomes
        ↓
Less supervision and better continuity
```

This direction is strong because it responds to the biggest weaknesses in the current ecosystem: fragmentation, supervision burden, reliability decay, unsafe authority, unclear memory, and lack of continuity.

It is also difficult because the feature-level space is crowded. Omarchy-bot must earn its identity through better responsibility continuity and real reduction in user effort.

## Source documents

- [OMARCHY_BOT_RESEARCH.md](OMARCHY_BOT_RESEARCH.md) — initial product and competitor research.
- [competitors.md](competitors.md) — open-source competitor research.
- [DEEP_RESEARCH_12_ROUNDS.md](DEEP_RESEARCH_12_ROUNDS.md) — 12-round research report with claim ledger and counter-evidence.

## Current status

The idea-shaping research phase is complete. No MVP, architecture, implementation, pricing, or monetization decision is included here.
