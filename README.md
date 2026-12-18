# pg-toolkit

[![CI](https://github.com/pg013c/pg-toolkit/actions/workflows/ci.yml/badge.svg)](https://github.com/pg013c/pg-toolkit/actions/workflows/ci.yml) [![Release](https://img.shields.io/github/v/release/pg013c/pg-toolkit)](https://github.com/pg013c/pg-toolkit/releases) [![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

My Claude Code toolkit, split into family plugins you install separately: the skills, agents and hooks I carry from project to project. It packages one way of working with a coding agent: the agent proposes and builds, the human approves at the spec, the plan, the review triage and the merge, and every behaviour change lands test-first, visible in git history.

## Requirements

- Claude Code with plugin support (`claude plugin --help` works).
- `git` and `jq` (the hooks read the tool call with `jq`; without it `tdd-guard` warns and does not protect tests).
- Optional: `gh` for `/pg-dev:ship` and `/pg:new-command` to open pull requests; a connected Slack integration for `/pg-comms:slack-triage`; a connected docs integration (and optionally Slack) for `/pg-notes:project-docs`; the project's own formatters for `format-on-edit`.

## Install

The toolkit is a marketplace of ten plugins, one per family (see [Commands](#commands)). Install only the families you use; each works on its own, and a skill offers a command of another family only when that family is installed. The workflow below needs `pg-dev`.

From GitHub:

```bash
claude plugin marketplace add pg013c/pg-toolkit
claude plugin install pg-dev@pg-toolkit
```

Then any of `pg`, `pg-test`, `pg-vps`, `pg-project`, `pg-idea`, `pg-sales`, `pg-comms`, `pg-notes` and `pg-content` the same way, for example `claude plugin install pg-idea@pg-toolkit`. To keep a family to some projects only, turn it on in that project's `.claude/settings.json` under `enabledPlugins` instead of everywhere.

From a local clone. The plugins are read straight from the folder, so edits apply in the next new session:

```bash
claude plugin marketplace add <path to your clone>
claude plugin install pg-dev@pg-toolkit
```

Check it: `claude plugin details pg-dev@pg-toolkit` lists 22 skills, 2 agents and 2 hooks.

Update an install from GitHub: `claude plugin marketplace update pg-toolkit`, then `claude plugin update <plugin>@pg-toolkit` for each installed plugin. Remove: `claude plugin uninstall <plugin>@pg-toolkit`. All plugins share one version.

## Quick start

In the repository you work on, start Claude Code and run:

1. `/pg-dev:init` once. It asks before creating anything and never overwrites files. Use `/pg-dev:init --minimal` for a take-home or live-coding task.
2. A feature: `/pg-dev:spec <what it should do>` → approve → `/pg-dev:plan F-01` → approve → `/pg-dev:tdd F-01` once per step → `/pg-dev:review F-01` → decide each finding → `/pg-dev:tdd F-01 <finding>` for each `fix` → `/pg-dev:ship F-01`.
3. A small fix or chore: `/pg-dev:quick <what to change>`. If it is not small, it says so and suggests `/pg-dev:spec`.

The human approves at four points: the spec, the plan, the review triage and the merge (see [Workflow](#workflow)). Skills commit their own work after each approval; pushing and opening a pull request always waits for an explicit yes, and nothing is ever merged by the agent.

## Workflow

The `pg-dev` workflow takes one feature from an idea to a pull request. The agent writes the spec, the plan, the tests and the code, and commits its own work. The human steps in at four gates: approving the spec, approving the plan, deciding each review finding, and merging. Each stage leaves a file or commits in the repository, so the next stage, a reviewer or a new session starts from what is written down, not from the chat.

```mermaid
flowchart TD
    init["/pg-dev:init<br/>once per repository"] --> spec
    spec["/pg-dev:spec<br/>spec.md: scope and acceptance criteria"] --> g1{{"Human: approve the spec"}}
    g1 -- changes --> spec
    g1 -- approved --> research
    research["/pg-dev:research<br/>optional, for unfamiliar code"] -.-> plan
    g1 -- approved --> plan
    plan["/pg-dev:plan<br/>plan.md: red/green steps"] --> g2{{"Human: approve the plan"}}
    g2 -- changes --> plan
    g2 -- approved --> red
    subgraph tdd ["/pg-dev:tdd, once per plan step"]
        red["Red: failing tests<br/>commit test(...)"] --> green["Green: code that passes, tests locked<br/>commit feat(...)"]
    end
    green -- next step --> red
    green -- last step --> review
    review["/pg-dev:review<br/>fresh-context reviewer, review.md"] --> g3{{"Human: decide each finding"}}
    g3 -- fix --> fixstep["/pg-dev:tdd F-xx finding<br/>red/green pair per finding"]
    fixstep --> g3
    g3 -- "all decided" --> ship
    ship["/pg-dev:ship<br/>prove criteria, update docs, open the PR"] --> g4{{"Human: merge"}}
```

| Stage | Command | What happens | Leaves behind | Backlog status |
|---|---|---|---|---|
| Set up | `/pg-dev:init` | Adds `.pg/`, the workflow docs, standards and the check command to `CLAUDE.md`. Asks before creating anything. In a project set up before 0.22.0 it offers to rename the old `/pg:<name>` commands in the copied docs. | `.pg/`, `docs/`, a `CLAUDE.md` section | |
| Spec | `/pg-dev:spec <what>` | Reads the backlog, ADRs and code, drafts the spec, asks at most five questions with recommended answers, writes acceptance criteria as Given / When / Then. Creates the branch `feat/F-xx-<name>`. | `spec.md`, commit `docs(F-xx): add spec` | `todo` → `spec` |
| Research (optional) | `/pg-dev:research F-xx` | Read-only look at the area the feature touches: what exists, what to reuse, what is risky, with file references. | `research.md` | |
| Plan | `/pg-dev:plan F-xx` | Designs against the standards and ADRs, splits the work into steps of 15 to 60 minutes, each naming its tests first, and maps every acceptance criterion to a step. | `plan.md`, commit `docs(F-xx): add plan` | `spec` → `building` |
| Build | `/pg-dev:tdd F-xx`, once per step | Red: writes the tests, shows them failing, commits. Green: writes the smallest code that passes, runs the check command, commits. The `tdd-guard` hook keeps test files read-only during green. | a `test(...)` and a `feat(...)` commit per step | |
| Review | `/pg-dev:review F-xx` | Runs the check command, then the `pg-dev:reviewer` agent reads only the diff, spec, plan and standards, never the conversation that built it. Every finding is verified before it is written down. | `review.md`, commit `docs(F-xx): add review` | `building` → `review` |
| Triage | you | For each finding: `fix`, `backlog` or `reject: <reason>`. Each `fix` goes through `/pg-dev:tdd F-xx <finding>`. | decisions in `review.md`, a red/green pair per fix | |
| Ship | `/pg-dev:ship F-xx` | Runs each acceptance criterion's test and notes it next to the criterion, checks every finding is decided, updates README, architecture docs, ADR index and backlog, then asks before pushing and opening the PR. Without a remote, writes `SUBMISSION.md`. | the pull request | `review` → `done` |
| Merge | you | The agent never merges; `git-guard` refuses `gh pr merge` and pushes to the main branch. | | |

**Why test first, in two commits.** The failing test is committed before the code, so the history shows what was specified before it was built, and the code commit cannot quietly loosen the test it has to pass. A test that turns out wrong is fixed in its own `test(...)` commit that says why. The full log of one feature is in [`examples/`](examples/README.md).

**Other paths:**
- **A small fix or chore:** `/pg-dev:quick <what>` skips the spec and plan. Branch, red/green when behaviour changes, check, commit. If the change turns out bigger, it stops and suggests `/pg-dev:spec`.
- **A hard-to-reverse decision** (a new dependency, service or protocol, a changed standard): `/pg-dev:adr` before the code that depends on it.
- **A change to a prompt, tool schema, retrieval or model:** `/pg-dev:eval-run F-xx` before the review.
- **A whole PRD:** `/pg-dev:build` splits it into features and takes each one through spec, plan, tdd, review and ship, still stopping at your gates (or answering them itself with `--autopilot`, recording every decision).
- **Hands off after the spec:** `/pg-dev:autopilot F-xx` takes a feature with an approved spec through plan, tdd, review, its own triage and ship to an open pull request without asking, recording every decision it took, and speaks only when it stops or the pull request is ready.
- **Before merging someone else's work:** `/pg-dev:audit-branch` or `/pg-dev:pr-review`; in CI, `/pg-dev:release-gate`.

## Example

[`examples/`](examples/README.md) follows one invented feature through the whole workflow: the spec, the plan, the review and the git history each stage leaves behind, including the moment the TDD guard stops the agent from loosening a test.

## What `/pg-dev:init` adds to a project

```text
.pg/                       marker that turns the hooks on for this repository
.pg/state/                 TDD phase (gitignored)
.pg/test-paths             optional: your test globs, one per line, replacing the defaults
.pg/allow                  optional: git-guard rules lifted here (force-push, push-main, merge)
.pg/protected              optional: ports, paths and commands of your own running instance
CLAUDE.md                  a "pg workflow" section: check command, test command, main branch
docs/workflow.md           the process
docs/backlog.md            features F-01, F-02, ... and their status
docs/adr/                  decision records and their index
docs/standards/            rules with ids the plan, the code and the review follow (below)
docs/data-inventory.md     personal data and processors, when privacy.md is copied
docs/features/_templates/  spec, plan and review templates
```

Standards, each rule with an id the reviewer cites:

| File | Ids | Copied when |
|---|---|---|
| `general.md` | `GEN-` | always |
| `testing.md` | `TEST-` | always |
| `security.md` | `SEC-` | always (mapped to the OWASP Top 10:2025 and ASVS 5.0) |
| `ai.md` | `AI-` | the project depends on a model SDK or calls a model API (mapped to the OWASP Top 10 for LLM and for Agentic Applications) |
| `privacy.md` | `PRIV-` | the project stores data about people (GDPR, plus the AI Act for AI features); asks when unsure |
| `performance.md` | `PERF-` | the project is a service or app with a server, database, jobs or UI |
| `accessibility.md` | `A11Y-` | the project has a web or mobile UI (WCAG 2.2 AA) |
| `<stack>.md` | your prefix | always, drafted from what the project already does |

`/pg-dev:init` lists the files it skipped and why. Run it again later to add one; it only adds what is missing. The files are the project's own from then on: edit them with the team.

Each feature then gets `docs/features/F-xx-<name>/` with `spec.md`, `plan.md` and `review.md`, and a branch `feat/F-xx-<name>`. `--minimal` creates only `.pg/`, `docs/workflow.md` and the feature templates.

The skills run the project's **check command** from `CLAUDE.md` (for example `make check`) before every code commit. If the project has none, `/pg-dev:init` proposes one.

## Commands

### `pg-dev`

Development: the spec-first, test-first workflow, audits, evals, release and deploy. Also holds the agents and the hooks.

| Command | What it does |
|---|---|
| `/pg-dev:init` | Sets up a repository: `.pg/`, workflow, backlog, ADR and feature templates, baseline standards, the check command in `CLAUDE.md`. `--minimal` for a time-boxed task. Run again in a project set up before 0.22.0 to list the old `/pg:<name>` commands in its copied docs and, after your yes, rename them to the family names; feature history stays as written. |
| `/pg-dev:spec` | Interview, then a one-page spec with testable acceptance criteria. |
| `/pg-dev:plan` | Research, then a plan of red/green steps, each naming its tests first. |
| `/pg-dev:research` | Read-only investigation of a question or a feature's area: what exists, what to reuse, what is risky, with file references. For a feature it writes `research.md`, which `/pg-dev:plan` starts from. |
| `/pg-dev:tdd` | One plan step or review finding: a `test(...)` commit that fails, then a `feat(...)` commit that passes. |
| `/pg-dev:review` | Independent review by the `pg-dev:reviewer` agent in a fresh context; findings verified and triaged by the human. |
| `/pg-dev:ship` | Proves every acceptance criterion, updates docs, opens the pull request after your yes. Without a git remote it writes `SUBMISSION.md` instead. |
| `/pg-dev:quick` | A small fix or chore in one pass, test-first when behaviour changes. |
| `/pg-dev:adr` | A numbered architecture decision record. |
| `/pg-dev:adr-recover` | Recovers the decisions an existing codebase already made from its code, configuration, dependencies and history, proposes them with evidence and certainty, and writes the ones you pick as ADRs marked as recorded after the fact. |
| `/pg-dev:onboard` | First look at a project you take over: reads the code, docs and git history without running anything and reports in chat how it understands the project, how to run it, the state of the repository, what is missing before work can start (security red flags, data-destroying scripts, docs drift, dependency health, tests and CI), decisions, questions for the previous owners and a readiness percentage. Offers to draft `README.md` and `CLAUDE.md` only when they are missing. Read-only. |
| `/pg-dev:audit-branch` | Audits one branch against a base before merging: security, error handling and logs, compliance, architecture with build and tests run, and merge risks. Writes a report in chat with a merge-readiness percentage, risk per area and what to fix. Read-only. |
| `/pg-dev:audit` | Audits the whole repository in one area or all: security, ai, privacy, architecture, dead-code, performance, accessibility. Every finding verified, with an id, severity, location, rule, evidence, fix and size, ready to become a backlog item. Read-only; `--save` writes the report to `docs/audits/`. |
| `/pg-dev:refactor` | Restructures code without changing behaviour, from one `/pg-dev:audit` finding, a backlog entry or a named scope: characterization tests pin the current behaviour first, then small `refactor(...)` commits with the tests locked and the checks run after each. Stops when behaviour, a test or an ADR would change. |
| `/pg-dev:pr-review` | Reviews one PR, a list of PRs or a branch: correctness, business logic, security, infrastructure, docs, tests and merge risks, with the project's checks run. Reports a 0-10 safety score in chat, drafts the review and posts it as approve (7 or more) or request changes only after your yes, then offers a note to the author, sent on Slack after a yes. `--follow-up` reviews a followed PR again; `--auto` runs unattended for a scheduler and `--auto --decide` also approves or requests changes behind hard gates. |
| `/pg-dev:release-gate` | Unattended gate for CI: checks the changes against a base and writes a FAIL, WARN or PASS verdict as `gate.json` plus a markdown summary for a pull-request comment. Never asks, never posts. |
| `/pg-dev:eval-run` | Runs the project's evaluation suite for model behaviour, compares each metric with its target and the last baseline, explains regressions through the `pg-dev:eval-analyst` agent and records the run. |
| `/pg-dev:report` | A report for a reader who does not read code, grounded in the code, docs and history, in plain language, with every claim tied to an entry in a separate evidence file a developer can check. |
| `/pg-dev:cleanup` | Lists stale local branches and worktrees with what would be lost, and deletes only what you approve, printing how to restore each branch. |
| `/pg-dev:build` | Builds a whole PRD (`--autopilot` answers the gates itself, recording every decision): splits it into features, then takes each one through spec, plan, tdd, review and ship, every stage in its own Sonnet subagent. You approve the split, each spec, each plan and each review triage; pushing waits for your yes. |
| `/pg-dev:autopilot` | Takes one feature whose spec you approved to an open pull request without asking: plan if missing, every tdd step, review, its own triage of the findings, ship, push and pull request. Records each decision it took in `plan.md`, `review.md` and the pull request, stops on anything outside the workflow or needing an ADR, and never merges. |
| `/pg-dev:deploy` | Deploys the project by a recipe in `docs/deploy.md`: `init` works it out from the project's files and writes it after your yes, `apply` runs preflight, shows the plan and after your yes builds, ships, migrates, clears caches and verifies, asking again before irreversible steps; `add-step` extends the recipe. |

### `pg-test`

A running app, checked the way its users use it.

| Command | What it does |
|---|---|
| `/pg-test:setup` | Sets up `docs/scenarios/` in a project: a README with the scenario format (id, role, account, preconditions, steps, expected result, priority, read-only or writes-data) and a `roles.md` with the app's roles, an account for each and the environments scenarios may run in, read from the code and seed data. Writes after your yes. |
| `/pg-test:generate` | Writes scenarios per role from the routes, endpoints, access rules and seed data: happy paths, denials between roles and edge cases, after you approve a coverage map. Updates existing scenarios by id and flags where the code disagrees with the docs. |
| `/pg-test:run` | Runs scenarios in a browser (all, a role, ids or a tag) with the accounts in `roles.md`, and writes a dated report with pass, fail, blocked or skipped, observed against expected and screenshots of failures. Write scenarios run only locally; shared environments get read-only ones in a session you signed in to. |

### `pg-vps`

A Linux server you run over SSH. Server facts live in the project's `docs/ops.md`; every command reads by default and changes the server only after a dry run and your yes.

| Command | What it does |
|---|---|
| `/pg-vps:recon` | First look at the server over SSH: system, containers and compose projects, proxy hosts, certificates, public ports, firewall, cron and timers, backups, access. Agrees the allowed public ports with you and after your yes writes `docs/ops.md`, which every `pg-vps` command reads, and `docs/server.md`. Read-only on the server. |
| `/pg-vps:health` | Health report, each check red, amber or green: disk, inodes, memory, load, suspicious processes, containers, HTTP per host, certificates, updates, reboot, system support, backup age, public ports against the allowed list, SSH logins. `--brief` for a daily scheduled run, `--save` writes it to `docs/reports/`. Read-only. |
| `/pg-vps:security-scan` | Security audit: exposed ports and compose `ports:`, firewall against what the container runtime publishes, SSH, brute-force blocking, weak passwords judged on the server without printing them, risky database roles, signs of compromise, untagged images, system version. Findings ranked with evidence and a fix. Read-only. |
| `/pg-vps:prune` | Frees disk space: build cache, unused images, stopped containers, dangling volumes, container logs, journal, package cache, old kernels. Dry run with the space each frees first, then a yes per category and a typed confirmation per volume. |
| `/pg-vps:backup` | Backups with restic and an rclone remote: `setup` installs a script that dumps every database, a systemd timer, retention and an optional success ping, after showing every file; `status` shows snapshot age and size per database and what is not covered; `run` backs up now; `pull` copies the latest dumps to this machine. |
| `/pg-vps:restore-test` | Restores one database from the latest backup into a temporary container with no network, compares tables and row counts with production, removes the container and records the result in `docs/ops.md`. |
| `/pg-vps:incident` | Triage of a suspected break-in: preserves evidence locally before any change, collects indicators, builds a timeline, judges the reach and writes `docs/incident-<date>-<slug>.md` with a runbook. Containment steps run only after a yes for each. |
| `/pg-vps:harden` | Baseline hardening one step at a time: SSH by key only, brute-force blocker, firewall that covers container ports, automatic security updates, swap, container log rotation, journal limit, database connection logging. Each step shows the diff and its undo, and waits for a yes; SSH and firewall changes are verified from a second connection. |
| `/pg-vps:project-add` | Adds a project safely: lints its compose file (no published database ports, secrets in an env file, pinned tags, restart policy, healthchecks, log limits), then after a yes per part starts it, adds its proxy host and certificate, registers it in backups and health checks and records it in `docs/ops.md`. |
| `/pg-vps:inventory` | Compares what runs on the server (containers, ports, proxy hosts, certificates, cron jobs, volumes, databases) with `docs/server.md` and `docs/ops.md`: what appeared, disappeared or differs. `--update` edits the docs after a yes. Read-only on the server. |
| `/pg-vps:updates` | Reviews package updates (security apart), the system release and its end of support, newer image versions and version drift between projects, then plans the updates in a safe order with a backup before each. Applies nothing. |
| `/pg-vps:logs` | Reads a container's or service's logs for a time range and answers a question about them: groups errors, finds the first occurrence and spikes, flags brute force, shell commands through a database and 5xx bursts. Read-only. |
| `/pg-vps:monitor-setup` | Sets up monitoring that runs on the server without an agent (a check script on a timer or an uptime monitor in a container) for disk, containers, HTTP, CPU, new public ports and certificates, alerting on change to a channel you pick. Installs after a yes and sends a test alert. |
| `/pg-vps:migrate-server` | Moves everything to a new server: a checklist from the old one, provisioning with hardening, one project at a time (fresh backup, restore, compose, proxy host, DNS), verification, and switching the old server off only at the end. Every server or DNS change waits for a yes. |

### `pg-project`

One folder per project, holding its code repositories, docs and side work, with a map in its top `CLAUDE.md` that tells the assistant what each component is, who owns it, who may see it, who the people and channels are and where to find what.

| Command | What it does |
|---|---|
| `/pg-project:bootstrap` | Sets up one folder for a whole project, or tidies an existing one: looks at what is there without changing anything, interviews you about people, channels (shared or internal), repositories, docs and side work, then after one yes clones the repositories, creates the folders and writes the top `CLAUDE.md` with the map of components, owners, visibility, dependencies, confidentiality rules, people, channels and where to find what. Never pushes or sends. |
| `/pg-project:add` | Adds one thing to a project set up by `bootstrap`: a repository (cloned), a side folder, a docs archive, a person, a channel or a link, asking only for what the map needs and applying the change after your yes. |
| `/pg-project:check` | Compares the map with the disk: missing or unlisted folders, remotes that differ, internal components with a remote, uncommitted or unpushed work, missing owners or visibility, broken paths and unknown channels, ranked by severity. Fixes only the map, after your yes. Read-only towards repositories. |

### `pg-idea`

Ideas before anything is built.

| Command | What it does |
|---|---|
| `/pg-idea:idea-note` | Turns a raw idea, often one sentence, into a structured half-page note (problem, how it works, value, risks, first step, tags), shows it in chat and saves it into your notes repository after your yes. |
| `/pg-idea:ideate` | Talks an idea for an app, a game or a tool through before anything is built: a report in chat with how the assistant understands it, strengths, weaknesses, gaps, ways to build it, directions to grow and extra features, refined in later rounds. Writes nothing. |
| `/pg-idea:brainstorm` | Generates as many ideas as possible around yours: features, variants, related products, directions to grow, markets, ways to earn and wild cards, from several subagents with different creative lenses, merged into numbered clusters in chat. Later rounds give more, expand or combine ideas. Writes nothing. |
| `/pg-idea:problem-to-app` | Starts from a problem or an area of life and proposes three products that could solve it, each in a different form (mobile, web, AI assistant, bot and more), with users, MVP, how it earns, competitors and risk, plus a recommended pick. Later rounds give more, expand one or save it with `/pg-idea:idea-note`. Writes nothing. |
| `/pg-idea:prd` | Turns an idea, and any notes, code or old documents about it, into a build-ready PRD/BRD for a coding agent through an iterative interview: checks six areas, points out bottlenecks, proposes options with a recommendation and ends every reply with a readiness percentage. On your command writes the document in one markdown block. Writes nothing without your yes. |

### `pg-sales`

Prospecting for your own services or products, in four chained steps.

| Command | What it does |
|---|---|
| `/pg-sales:offer` | First of four prospecting steps: reads the website of your own service or product (or a description) and writes `offer.md` with what is sold, the value in the buyer's words, proof, weak spots of the page, pricing hints and two or three ICP hypotheses. Proposes `/pg-sales:icp`. Sends nothing. |
| `/pg-sales:icp` | Second prospecting step: picks one segment from `offer.md` with you and writes `icp.md` with the company profile, decision maker and problem, buying signals, exclusions, the recommended channel and a legal risk table per country and channel (not legal advice). Proposes `/pg-sales:leads`. |
| `/pg-sales:leads` | Third prospecting step: finds companies with a buying signal, then the right person, in public sources only (no scraping, no paid data), and writes `leads.md` with sourced signals and contacts, a fit score and a risk flag, skipping suppressed and earlier leads. `--count`, `--channel`. Proposes `/pg-sales:outreach`. |
| `/pg-sales:outreach` | Last prospecting step: writes a connection note, a first message without an offer and one follow-up per lead from `leads.md`, in the lead's language, plus a manual sending checklist. Never sends anything. |

### `pg-comms`

Messages with people: triage, replies, inbox.

| Command | What it does |
|---|---|
| `/pg-comms:slack-triage` | Reads the Slack messages an instruction points at and writes a sectioned report in chat, one section per item: topic, quoted fragment, the concrete problem, first analysis and the action for you. Read-only. |
| `/pg-comms:draft-reply` | Drafts a reply to a message or thread after reading it, in the right voice (first person and unsigned when you send it), and sends it only after you approve the exact text. |
| `/pg-comms:inbox-loop` | Works through an inbox with you: one list of everything waiting, then one item at a time with a reminder, a recommendation and a draft; records each outcome in a tracker. Never sends anything itself. |

### `pg-notes`

Your notes repository and private archives.

| Command | What it does |
|---|---|
| `/pg-notes:save-note` | Saves an idea, analysis or artifact from the conversation into your notes repository: right folder, dated name, frontmatter, self-contained, confidential details rewritten out; commits and pushes. |
| `/pg-notes:project-docs` | Keeps a private archive of a client project's shared materials in a local git repository with no remote: `init` writes an index of sources, people, dates and repos; `snapshot` exports each shared document to markdown; `refresh` re-reads them since the stored revision, commits what changed and reports it per document, optionally with new Slack messages. Never pushes or sends. |
| `/pg-notes:inbox-tidy` | Sorts the notes repository's inbox: proposes a folder, name and frontmatter per item, flags confidential items with whether they were already pushed, and applies only the approved plan. |
| `/pg-notes:progress` | Writes a short progress note at the end of a session into `docs/progress/`: done, decided, open, next, each linked to commits and files. |

### `pg-content`

Material for an audience.

| Command | What it does |
|---|---|
| `/pg-content:deck` | A presentation in two approved steps: an outline slide by slide with speaker notes, then one self-contained HTML file that works offline, moves with the keyboard, shows notes and prints to PDF. |
| `/pg-content:workshop` | Designs a workshop or training: outcomes, pre-survey, timed agenda, hands-on exercises on participants' own tasks, facilitator guide, feedback survey with a recommendation score and a follow-up plan. |
| `/pg-content:design-system` | Designs a design system and every screen in approved stages: style-tile directions, a sitemap, tokens for light and dark themes and components, desktop and mobile mockups with their states, a visual check, and a developer handoff; `--update` applies comments. |

### `pg`

General commands that fit no family, and the command that extends this toolkit.

| Command | What it does |
|---|---|
| `/pg:new-command` | Adds one or more commands to this toolkit, in the family they belong to, from a description of what each should do, then commits on a branch and opens a pull request to `main`. |
| `/pg:mock-interview` | Practise a job interview with the assistant as a recruiter, manager, tech lead or CTO, one question at a time with real follow-ups, then a report with a readiness percentage and better answers built from your own facts. `--talk` rehearses a presentation and its Q&A. |
| `/pg:improve-prompt` | Rewrites a prompt as a prompt engineer so a model understands it without guessing: goal, context, structure, constraints, output format and definition of done. Returns the improved prompt in one copyable block with what changed and why, refined in later rounds. Writes nothing. |
| `/pg:discuss` | Talks a task through before doing it: how it understands the task, two or three approaches with pros and cons, a recommendation, risks and questions, grounded read-only in the repository. Continued round by round, ends with a summary of what was agreed. No code, files or artifacts. |
| `/pg:orchestrate` | Makes the current session a coordinator: you hand it topics, it clarifies each with you and writes the spec and plan on the strong model, then starts a sub-session on Sonnet that implements the plan (through `/pg-dev:autopilot` in a pg repository). It answers the sub-sessions' questions from the spec and plan, checks each result before reporting, and speaks only when it needs you, something broke or a topic is done. Never merges. |
| `/pg:analyze-doc` | Analyses any document, file, page, message or pasted text against its purpose: the purpose with certainty and clarity scores, how far it achieves it as a percentage, what is valuable, inconsistencies, and suggestions to reach 100%, each in its own section of a report in chat. Read-only. |

## Hooks

They come with `pg-dev` and act only in a repository with a `.pg/` directory.

- **tdd-guard** (before edits): while `.pg/state/tdd-phase` says `green`, test files are read-only, so the code commit cannot quietly change the tests it must pass. `/pg-dev:tdd` and `/pg-dev:quick` set and clear the phase. Test paths: defaults for common stacks (`tests/`, `__tests__/`, `*.test.*`, `*.spec.*`, `*_test.go`, `test_*.py`, `*Test.java`, ...; full list in `plugins/pg-dev/hooks/lib/test-paths.sh`), or `.pg/test-paths`, one glob per line, where `*` also matches `/`. If a session gets stuck in green, `rm .pg/state/tdd-phase` unlocks it.
- **git-guard** (before shell commands): refuses force pushes, pushes to the main branch (`main` or `master`, named or as the current branch) and `gh pr merge`, so the human stays the one who merges. A line in `.pg/allow` lifts a rule for that repository: `force-push`, `push-main`, `merge` (for example `push-main` in a solo repository that works on main).
- **protect-instance** (before shell commands): refuses commands that would stop or change the instance you work with, listed in `.pg/protected`, one per line: `port 4600` (killing whatever listens on it), `path ~/.app-data` (removing or moving it), `command pnpm app:*` (running a matching command). The agent then uses a throwaway data directory and a free port instead.
- **format-on-edit** (after edits): runs the formatter of the project that owns the file: prettier, ruff, gofmt or rustfmt. A missing formatter is skipped.

## Agents

- **pg-dev:reviewer**: read-only, started by `/pg-dev:review` with only the git range, the spec, the plan and the standards, never the conversation that built the change. Checks correctness, security and AI (against the OWASP lists the standards map), privacy, design, performance, accessibility, tests and maintainability, against whichever standards the project has. Returns findings with severity, location, the rule broken and a fix.
- **pg-dev:eval-analyst**: read-only, started by `/pg-dev:eval-run` when a metric misses its target or regresses. Groups the failing cases, follows a few end to end and says where each group fails: retrieval, ranking or context, the model, output handling, or the case itself.

## Development

```bash
scripts/check.sh
```

Runs the hook tests, JSON, frontmatter and family checks, `shellcheck` and `claude plugin validate` when installed; CI runs the same. Hook changes are test-first, and nothing is copied from employer or client material; see [CLAUDE.md](CLAUDE.md). Changes are listed in [CHANGELOG.md](CHANGELOG.md); how to contribute and release is in [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence

[MIT](LICENSE).
