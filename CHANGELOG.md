# Changelog

## Unreleased

## 0.28.0 (2026-12-18)

- pg-dev: `/pg-dev:autopilot` takes a feature with an approved spec to an open pull request without asking - plan, tdd, review, its own triage and ship - recording every decision it took and never merging.
- pg: `/pg:orchestrate` turns a session into a coordinator that specifies each topic you give it, has a Sonnet sub-session implement it, answers the sub-session's questions and checks the result, and speaks only when it needs you or a topic is done.

## 0.27.0 (2026-12-02)

- pg-project: a new family for one folder per project that holds its code repositories, docs and side work, with a map of every component, its owner and visibility, people, channels and where to find what in the folder's top `CLAUDE.md`. Install it with `claude plugin install pg-project@pg-toolkit`.
- pg-project: `/pg-project:bootstrap` sets up a project folder from what is already there and a short interview, clones its repositories, creates its docs and side folders, and writes the map in its top `CLAUDE.md` after one yes.
- pg-project: `/pg-project:add` adds one repository, side folder, docs archive, person, channel or link to a project and its map after a yes.
- pg-project: `/pg-project:check` reports where the map no longer matches the folder, internal material at risk first, and fixes the map after a yes; read-only towards repositories.

## 0.26.0 (2026-11-29)

- pg-vps: `/pg-vps:incident` preserves evidence first, then builds a timeline, judges the reach and writes an incident report with a runbook; containment only after a yes per step. `/pg-vps:security-scan` suggests it when it finds signs of compromise.
- pg-vps: `/pg-vps:harden` applies baseline hardening step by step with a diff, an undo and a yes for each, never locking you out.
- pg-vps: `/pg-vps:project-add` lints a compose file, then deploys the project, its proxy host and certificate, backup and docs entry, each part after a yes.
- pg-vps: `/pg-vps:inventory` diffs the server against `docs/server.md` and `docs/ops.md` and updates the docs after a yes.
- pg-vps: `/pg-vps:updates` reviews packages, the system release, image versions and drift, and plans the updates in a safe order; applies nothing.
- pg-vps: `/pg-vps:logs` answers a question such as "why does the API return 502" from the logs, with grouped errors, spikes and suspicious patterns; read-only.
- pg-vps: `/pg-vps:monitor-setup` installs server-side checks with alerts on change to a channel you pick, after a yes, and sends a test alert.
- pg-vps: `/pg-vps:migrate-server` moves projects to a new server one at a time with a resumable migration log, keeping the old server until the end.

## 0.25.0 (2026-11-29)

- pg-vps: a new family for looking after a Linux server you reach over SSH: recon, health, security, cleanup, backups and restore tests. Install it with `claude plugin install pg-vps@pg-toolkit`.
- pg-vps: `/pg-vps:recon` looks a server over through SSH and, after your yes, writes `docs/ops.md` (alias, projects, allowed ports, backups) and `docs/server.md`; read-only on the server.
- pg-vps: `/pg-vps:health` rates the server red, amber or green on disk, memory, load, processes, containers, hosts, certificates, updates, support, backups, ports and SSH; `--brief` for a daily scheduled run.
- pg-vps: `/pg-vps:security-scan` audits exposure, firewall, SSH, weak passwords (never printed), database roles, signs of compromise and images, with ranked findings and fixes; read-only.
- pg-vps: `/pg-vps:prune` frees disk space by category after a dry run, with a yes per category and a typed confirmation for every volume.
- pg-vps: `/pg-vps:backup` sets up (`setup`), checks (`status`), runs (`run`) and copies (`pull`) restic backups of every database and chosen paths; the backup runs on the server on its own timer.
- pg-vps: `/pg-vps:restore-test` restores one database into a temporary, network-less container, compares tables and row counts with production, cleans up and records the result.

## 0.24.0 (2026-11-29)

- pg-test: a new family for checking a running app the way its users use it, through test scenarios per user role. Install it with `claude plugin install pg-test@pg-toolkit`.
- pg-test: `/pg-test:setup` sets up `docs/scenarios/` with the scenario format and a `roles.md` of the app's roles, test accounts and environments, read from the code and seed data.
- pg-test: `/pg-test:generate` writes scenarios per user role from the code (happy paths, denials between roles, edge cases) after you approve a coverage map, updating existing ones by id.
- pg-test: `/pg-test:run` runs scenarios in a browser and writes a dated report with a result, observed against expected and a screenshot for each failure; data-writing scenarios run only locally.

## 0.23.0 (2026-11-28)

- pg-dev: `/pg-dev:init` run again in a project set up before 0.22.0 lists the old `/pg:<name>` commands left in the docs it copied (workflow, standards, templates, the `pg workflow` section of `CLAUDE.md`) and, after your yes, renames them to the family names; feature history, ADRs and reports stay as written.

## 0.22.0 (2026-11-28)

- All plugins: the single `pg` plugin is split into seven family plugins you install separately: `pg-dev` (the spec-first workflow, audits, evals, release, deploy, plus the agents, hooks and templates), `pg-idea`, `pg-sales`, `pg-comms`, `pg-notes`, `pg-content`, and `pg` for general commands (`discuss`, `analyze-doc`, `improve-prompt`, `mock-interview`, `new-command`). Commands are renamed from `/pg:<name>` to `/<family>:<name>`, for example `/pg-dev:spec`; the agents are `pg-dev:reviewer` and `pg-dev:eval-analyst`. All plugins share one version.
- All plugins: a skill offers a command of another family only when that family is installed.
- pg-dev: the README explains the workflow from spec to ship, with a diagram, a table of what each stage does and leaves behind, and the other paths (quick, ADR, evals, a whole PRD).
- pg: `/pg:new-command` picks the family for each new command by the Families rules in `CLAUDE.md`, puts it in `pg` when none fits, and proposes a new family (a new plugin) only when at least three commands share it and you say yes.

After updating: run `claude plugin marketplace update pg-toolkit`, then install the families you use, for example `claude plugin install pg-dev@pg-toolkit` (needed for the workflow, the hooks and `.pg/` projects); `pg` alone now holds only the general commands. Replace `/pg:<name>` with `/<family>:<name>` wherever you call commands by name: your `CLAUDE.md` files, scheduled tasks, scripts and notes. Projects set up with `/pg:init` keep the old names in the files it copied: replace them in `docs/workflow.md`, `docs/standards/general.md`, `docs/features/_templates/review.md` and any `CLAUDE.md` line that names a command; the `.pg/` marker and the hooks need no change, and feature history can stay as written.

## 0.21.0 (2026-11-28)

- `/pg:offer`: reads the website or description of your own offer and writes `offer.md` with its value, proof, weak spots, pricing hints and ICP hypotheses; the first of four chained prospecting commands.
- `/pg:icp`: picks one target segment from `offer.md` and writes `icp.md` with profile, signals, exclusions, channel and legal risk per country and channel.
- `/pg:leads`: finds a short list of sourced leads with a buying signal, a fit score and a legal risk flag, from public sources only, skipping suppressed and earlier leads.
- `/pg:outreach`: writes per-lead first messages that open a conversation without an offer, a follow-up and a manual sending checklist; never sends.

## 0.20.0 (2026-11-27)

- `/pg:design-system`: a design system and desktop and mobile mockups of every page, built in approved stages (directions, sitemap, system, screens), checked visually and handed off as CSS, Tailwind and JSON tokens with component specs; `--update` applies comments to an earlier result.

## 0.19.0 (2026-11-27)

- `/pg:onboard`: a read-only first look at an inherited project, reported in chat: understanding, how to run it, repository state, what is missing before work starts, decisions, questions and a readiness percentage; offers README.md and CLAUDE.md drafts only when they are missing.

## 0.18.0 (2026-11-26)

- `/pg:pr-review --auto [--decide]`: unattended mode for a scheduler. `--auto` posts review comments on PRs that request your review or are already followed; `--decide` also requests changes and approves only behind hard gates (score, green CI and checks, no sensitive paths, settings read from the default branch), with a cap on rounds and escalation to you.

## 0.17.0 (2026-11-26)

- `/pg:pr-review`: fast-forwards the local base branch before the review, and at the end offers to follow the pull requests; a followed one is reviewed again (`--follow-up`) when new commits, comments or reviews arrive, against the previous findings.

## 0.16.0 (2026-11-26)

- `/pg:pr-review`: review of one PR, a list or a branch across code, business logic, security, infrastructure, docs and tests, with a 0-10 safety score, a review posted as approve or request changes after your yes, and an optional note to the author.

## 0.15.0 (2026-11-26)

- `/pg:idea-note`: a raw idea written up as a structured half-page note, shown first and saved into the notes repository after a yes.
- `/pg:problem-to-app`: three worked-out product ideas for a given problem, each in a different form, with MVP, monetisation, competitors, risk and a recommendation.

## 0.14.0 (2026-11-25)

- `/pg:adr-recover`: retro ADRs for decisions an existing codebase already shows, proposed with evidence and certainty and written only for the ones you pick.
- `/pg:refactor`: one behaviour-preserving refactoring per run, from an audit finding, a backlog entry or a named scope, with characterization tests first and tests locked while the code moves.

## 0.13.0 (2026-11-25)

- `/pg:deploy`: a deploy recipe worked out from the project's files (`init`), run step by step with preflight, approvals and verification (`apply`), and extended on request (`add-step`).
- `/pg:analyze-doc`: a five-section report on any document against its purpose: purpose with certainty and clarity, achievement percentage, what is valuable, inconsistencies and suggestions.

## 0.12.0 (2026-11-24)

- `/pg:project-docs`: a private, local-only archive of a client project's shared documents, channels and dates, with markdown snapshots that `refresh` updates from the stored revision and summarises per document.

## 0.11.0 (2026-11-24)

- `examples/`: one invented feature followed through spec, plan, TDD, review and ship, with the history it leaves.
- `CONTRIBUTING.md` and `scripts/release.sh` (`prepare` makes the release commit, `publish` tags it and publishes the GitHub release).
- The plugin has an icon, homepage and repository links; the README has CI, release and licence badges.
- CI now runs `claude plugin validate` (strict for the marketplace) and checks that the README lists every skill, no missing ones, and the right counts.

## 0.10.0 (2026-11-24)

- `git-guard` hook: in pg projects, refuses force pushes, pushes to the main branch and `gh pr merge`; `.pg/allow` lifts each rule (`force-push`, `push-main`, `merge`).
- `protect-instance` hook: refuses killing a port, removing or moving a path, or running a command listed in `.pg/protected`, so the agent never stops the instance you work with.
- `/pg:build --autopilot`: after you confirm it, the coordinator answers the four gates with its own recommendation and records each decision in the document it approves; it still stops for anything outside the workflow, blockers, ADR-worthy decisions and stages that stop on their own.

After updating: in a pg project where the agent may merge pull requests or push to main, add `merge` or `push-main` to `.pg/allow`; otherwise those commands are now refused.

## 0.9.0 (2026-11-24)

- `/pg:save-note` and `/pg:inbox-tidy`: save a self-contained, confidentiality-checked note into your notes repository, and sort its inbox by an approved plan that flags anything already pushed.
- `/pg:draft-reply`: a reply drafted from the thread in the right voice, sent only after you approve the exact text.
- `/pg:inbox-loop`: an inbox handled one item at a time with a reminder, a recommendation and a draft, outcomes recorded in a tracker; it never sends anything itself.
- `/pg:progress`: a short session note in `docs/progress/` so work can be picked up without the conversation.
- `/pg:cleanup`: stale local branches and worktrees listed with what would be lost, deleted only on approval, with restore commands.

## 0.8.0 (2026-11-23)

- `/pg:report`: a plain-language report for a reader who does not read code, with every claim tied to an entry in a separate evidence file.
- `/pg:deck`: an outline you approve slide by slide, then one self-contained HTML presentation with keyboard navigation, speaker notes and a print-to-PDF layout.
- `/pg:workshop`: a workshop or training plan in a folder of markdown files: outcomes, pre-survey, timed agenda, exercises, facilitator guide, feedback survey and follow-up.
- `/pg:mock-interview`: interview practice with a chosen persona, one question at a time, ending with a readiness percentage and better answers built only from your own facts; `--talk` rehearses a presentation.

## 0.7.2 (2026-11-23)

- `/pg:eval-run`, from a real run: picks the suite when a project has several eval scripts, accepts an SDK or CLI login as the credential, asks before the first paid run with the case count and cost, keeps stdout-only results, finds baselines wherever the project keeps them (also another model's), tells a failure from a regression and a model comparison, records the run in the project's existing place, and never reruns a paid suite without a yes.
- `pg:eval-analyst` gets the eval command and traces each failing check through the scorer and the code that sets the checked field before blaming the prompt or model.

## 0.7.1 (2026-11-23)

- `/pg:audit`: finding ids are `<PREFIX>-A<n>` (for example `AI-A1`) so they never clash with rule ids, with fixed prefixes per area; severity and risk are defined; evaluation suites and anything that costs money are never run; disproved and unchecked candidates are kept apart; each finding shows its size and any extra locations.
- `/pg:research`: maps terms the code does not use to the closest concept and says so, checks every reference the answer and risks rest on and marks the rest `(unverified)`, keeps chat output short, and says which branch it commits on. `/pg:plan` summarises `research.md` and links to it.
- `/pg:release-gate`: short finding titles, rule names when the project's rules have no ids, and no empty findings table in the summary.

## 0.7.0 (2026-11-23)

- `/pg:research`: a read-only investigation of a question or a feature's area, with file references for what exists, what to reuse and what is risky. For a feature it writes `research.md`, and `/pg:plan` starts from it instead of researching again.
- `/pg:eval-run` and the `pg:eval-analyst` agent: run the project's evaluation suite, compare every metric with its target and the last baseline, explain regressions by the stage where they start, and record the run in `review.md` or `docs/evals/`. `/pg:init` adds an `Eval:` line to the "pg workflow" section when the project has a suite.
- `/pg:audit`: audits the whole repository in one area (security, ai, privacy, architecture, dead-code, performance, accessibility) or all of them, with verified findings that carry an id, severity, location, rule, evidence, fix and size, ready for the backlog.
- `/pg:release-gate`: an unattended gate for CI that writes a FAIL, WARN or PASS verdict as `gate.json` and a markdown summary for a pull-request comment. `/pg:init` gitignores `.pg/gate/`, its default output folder.
- Versioning: a pull request now ends with its own release commit; the tag and GitHub release follow the merge.

After updating: in a project set up earlier, add `.pg/gate/` to `.gitignore` if you run `/pg:release-gate` there without `--out`.

## 0.6.1 (2026-11-23)

- Removed `routines/` (the daily digest prompts). They were never part of the plugin and are no longer maintained here.

After updating: if you created scheduled tasks from `routines/`, they keep working; copy the prompts from the 0.6.0 tag if you want them again.

## 0.6.0 (2026-11-17)

- `/pg:discuss`: tell it the task you have to do and it talks it through with you - how it understands it, two or three approaches with a recommendation, risks, edge cases and questions, reading the repository read-only when the task is about it - round by round, ending with a summary of what was agreed. No code, no files, no artifacts.
- `/pg:improve-prompt`: give it a prompt, or a file holding one, and it rewrites it so a model understands it without guessing - goal and context added, a clear structure, vague words made concrete, contradictions removed - and returns it in one copyable block with what changed and why, plus questions where it had to guess. Later rounds refine it. It never runs the prompt.

## 0.5.0 (2026-11-16)

- `/pg:prd`: give it an idea, and optionally notes, code or old documents, and it interviews you as a principal architect until the spec is complete - business goal and MVP, tech stack, data model, flows and architecture, external dependencies, edge cases and non-functional requirements - pointing out bottlenecks, proposing options with a recommendation and ending every reply with a readiness percentage. On your command it writes a PRD/BRD for a coding agent in one markdown code block, ready for `/pg:build`.

## 0.4.0 (2026-11-13)

- `/pg:brainstorm`: give it an idea and it generates as many related ideas as it can - features, variants, related products, directions to grow, markets, ways to earn and wild cards - from several subagents with different creative lenses, merged into numbered clusters in chat with a short list worth a closer look. Later rounds give more, expand one idea, deepen a cluster or combine ideas. Nothing is built or sent.

## 0.3.0 (2026-11-06)

- Routines (outside the plugin): `daily-ai-news` and `daily-news`, scheduled-task prompts for the Claude desktop app that post a morning digest to Slack through webhooks read from `~/.config/daily-news/webhooks.env`. Setup in [routines/README.md](routines/README.md).
- `/pg:new-command`: describe what a command should do; it proposes a name and its own paraphrase of the goal, waits for your approval, then writes the skill, updates the docs, runs the checks, commits on a branch and opens a pull request to `main`.
- `/pg:slack-triage`: reads the Slack messages an instruction points at (a person, a channel, a time range) and writes a report in chat with one section per issue: topic, the quoted fragment, the problem stated concretely, a first analysis and the action for you. Read-only.
- `/pg:audit-branch`: audits a branch against a base (default `origin/main`) in a temporary worktree, using the project's own standards and compliance files first and the toolkit's standards where they are missing, and writes a report in chat with a merge-readiness percentage, risk per area, verified findings and what to do before merging. Read-only.
- `/pg:ideate`: give it an idea for an app, a game or a tool and it writes a sectioned report in chat - how it understands the idea, what is strong and weak, gaps, two or three ways to build it, directions to grow and extra features with wild cards - then refines it round by round. Nothing is built or written.
- `/pg:build`: give it a PRD and it splits it into features, then runs each one through the whole workflow - spec, plan, tdd step by step, review, ship - with every stage in its own subagent on the Sonnet model. You approve the split, each spec, each plan and each review triage; each push and pull request waits for your yes.
- Versioning rules in the toolkit's `CLAUDE.md`: pull requests add changelog lines only, and a tagged release with GitHub release notes follows each merge that users would notice. `/pg:new-command` reminds you to release after the merge.
- `security.md` takes the OWASP Top 10:2025 and ASVS 5.0 as its baseline and maps every Top 10 category to its rules. New rules close the gaps: SEC-13 (fail closed), SEC-14 (abuse cases for a new trust boundary), SEC-40 (hardened configuration), SEC-41 (security events logged and alerted).
- `ai.md` maps the OWASP Top 10 for LLM Applications 2025 and the Top 10 for Agentic Applications 2026 to its rules. New rules: AI-04 (pinned model and tool sources), AI-12 (no secrets in system prompts), AI-24 (the user's permissions, scoped credentials), AI-25 (traceable index and memory content), AI-26 (sandboxed generated code), AI-27 (confirmations show the real action), AI-34 (agent tool calls logged, agent can be stopped); AI-31 also caps input size.
- `pg:reviewer` checks security and AI changes against those OWASP maps and cites the OWASP category next to the rule id.

After updating: a project's standards are its own copies, and `/pg:init` never overwrites them. Compare them with the new templates and take what applies.

## 0.2.0 (2026-11-01)

- Standards: `ai.md`, `privacy.md` (GDPR and AI Act), `performance.md` and `accessibility.md` (WCAG 2.2 AA), plus a `docs/data-inventory.md` template.
- `/pg:init` copies each new standard only when the project shows it needs it, lists what it skipped and why, and can be run again to add a missing one.
- `pg:reviewer` reads every file in `docs/standards/` and checks AI, privacy, performance and accessibility, citing their rule ids.

After updating: in a project set up with 0.1.0, run `/pg:init` again to add the standards that apply.

## 0.1.0 (2026-11-01)

First release of the `pg` plugin.

- Skills: `init`, `spec`, `plan`, `tdd`, `review`, `ship`, `quick`, `adr`.
- Agent: `reviewer`, read-only, fresh context.
- Hooks: `tdd-guard` and `format-on-edit`, active only where `.pg/` exists.
- Templates: workflow, backlog, ADR, feature spec/plan/review, baseline standards (general, testing, security).
