# pg-toolkit

A Claude Code marketplace of family plugins: `pg-dev` holds the skills, agents and hooks of a spec-first, test-first workflow; the other families hold skills for testing a running app, looking after a server, setting up a project's workspace, ideas, sales, messages, notes and content, and `pg` holds the general ones. Public, MIT.

## Layout

- `.claude-plugin/marketplace.json`: the marketplace (`pg-toolkit`).
- `plugins/<plugin>/`: one plugin per family (see Families). `skills/<name>/SKILL.md` is invoked as `/<plugin>:<name>`; each plugin has its own `.claude-plugin/plugin.json`.
- `plugins/pg-dev/` also holds `agents/`, `hooks/` (`hooks.json` plus scripts) and `templates/` (files `/pg-dev:init` copies into a project).
- `tests/`: shell tests for the hooks. `scripts/check.sh` runs every check CI runs; `scripts/release.sh` prepares and publishes releases.
- `examples/`: an invented feature walked through the workflow, for readers of the README.

## Rules

- Everything is written from scratch. Never copy text or code from an employer's or client's toolkit, repository or document. Ideas are fine; their wording is ours.
- The toolkit is universal and public: it knows nothing about the work it is used for. No names of projects, clients, companies, products, domains, tasks, tickets or people (the author's name in `LICENSE` and the plugin metadata is the only exception), and no mention of the author's other tools, apps, servers or local paths. Skills talk about "the user's task tool", never a specific one. Examples are generic and invented (`<person>`, "the public site", "#ops"), never taken from a real conversation or project.
- Before every commit, check the diff for such details. `scripts/check.sh` also scans the repository for the terms listed in a local, untracked file (see Checks).
- English, plain and short. No private data: no emails, tokens or paths from other projects.
- Skills must work in any repository. They read project facts (check command, test paths) from the project, never assume a stack.
- Hooks do nothing in a project without a `.pg/` directory, and never block on their own errors: a missing tool is a warning, not a refusal.
- Hook changes are test-first: a `test(hooks): ...` commit with failing tests, then a `feat(hooks): ...` or `fix(hooks): ...` commit that does not touch `tests/`.
- Commit messages: Conventional Commits, scope `hooks`, `skills`, `agents`, `templates`, `ci` or `docs`. Every change a user would notice adds one line to `CHANGELOG.md` under `## Unreleased`, starting with the plugin it changes (`pg-dev: ...`); versions follow the Versioning section.

## Families

Every skill belongs to exactly one family, and every family is one plugin. A skill goes where its main object of work is:

- `pg-dev`: a code repository - specs, plans, implementation, review, audits, evals, release, deploy, reports on a codebase. Not here: thinking about an idea before there is a repository to change.
- `pg-test`: a running app checked the way its users use it - test scenarios per user role, generating them from the code, running them in a browser, reports of the runs. Not here: unit tests and TDD while writing code, and model evaluations (both `pg-dev`).
- `pg-vps`: a Linux server the user runs and reaches over SSH - recon, health, security scan, cleanup, backups and restore tests, incidents, hardening, updates, logs. Not here: deploying a repository by its recipe (`pg-dev`), and checking the app the way its users use it (`pg-test`).
- `pg-idea`: an idea before anything is built - critique, brainstorm, products from a problem, a PRD, an idea note. Not here: designing or building in a repository.
- `pg-sales`: selling the user's own services or products - offer, customer profile, leads, outreach. Not here: replying to messages that already arrived.
- `pg-comms`: messages with people - reading, triaging and replying to threads and inboxes. Not here: material prepared for an audience.
- `pg-project`: the folder that holds one project as a whole - its code repositories, docs and side work as components, and the map in its top `CLAUDE.md` of who owns each, who may see it, people, channels and where to find what. Not here: work inside one code repository (`pg-dev`), and the private archive of a project's shared documents (`pg-notes`).
- `pg-notes`: the user's notes repository and private archives - saving, sorting, progress notes. Not here: notes that belong in a project's own docs written by a `pg-dev` skill.
- `pg-content`: material for an audience - presentations, workshops, brand design and mockups. Not here: replies to a message.
- `pg`: general commands that fit no family, or would fit several equally, and commands about this toolkit itself. Not here: anything a family above clearly owns.

Placing a new skill:

1. Name its main object of work and pick the family whose "here" line matches and whose "not here" line does not.
2. On a tie, pick the family of the skills it hands over to or is started from most often.
3. When no family fits, put it in `pg` and add it to "Family candidates" below with the family it might start. Propose a new family only when at least three skills, existing or planned, share one object of work that no family covers; a new family is a new plugin (folder, `plugin.json`, marketplace entry, a line here, a README section) and needs the user's own yes.
4. When `pg` grows past about six skills, review it for a family hiding in it.
5. A skill that offers a command of another plugin offers it only when that plugin is installed, and still works without it.

Family candidates: none yet.

## Versioning

- Semantic versioning, one version shared by every plugin, in each `plugins/<plugin>/.claude-plugin/plugin.json`. A release bumps all of them, even a plugin that did not change. While it is 0.x: a new command, agent, hook, template, standard or family bumps the minor version; a fix or wording change bumps the patch. A change that needs action from users (a command removed or renamed, a changed file layout in projects) bumps the minor while 0.x and the major from 1.0.0, and gets an "After updating" note in the changelog.
- Commits add their lines under `## Unreleased`. A pull request with a change a user would notice ends with its own release commit, `chore: release x.y.z`, that bumps every `plugin.json` and turns `## Unreleased` into `## x.y.z (YYYY-MM-DD)`: installs from GitHub only see a new version, so unreleased changes do not reach them.
- Right after the merge, tag the release commit `vx.y.z` and publish a GitHub release with the same changelog section as its notes. `scripts/release.sh prepare <x.y.z>` makes the release commit and `scripts/release.sh publish` does the rest.

## Checks

```bash
scripts/check.sh
```

Runs the hook tests, JSON validation, skill frontmatter checks, the family checks (every plugin in the marketplace, in Families and in the README, one shared version), the private-terms scan and, when installed, `shellcheck` and `claude plugin validate`.

The private-terms scan reads `~/.config/pg-toolkit/private-terms` (or the file in `$PG_PRIVATE_TERMS`): one case-insensitive extended regex per line, `#` for comments. It lives outside the repository so the terms themselves are never published; without the file the scan is skipped.
