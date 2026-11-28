---
name: new-command
description: Add one or more commands to this toolkit from a plain description of what each should do - propose a name, the family plugin it belongs to (or a new family when none fits) and a paraphrase of each goal for your approval, write the skills, update README and CHANGELOG, run the checks, commit on a branch and open a pull request to main. Use from any repository whenever you want a new toolkit command; the argument is only what the command should do.
argument-hint: "<what the command should do; several commands as a list or separated by ;>"
---

# /pg:new-command <what it should do>

The argument describes the behaviour only. Where the toolkit lives, which family a command belongs to, how a skill is written and how the change is shipped are this command's job.

## Steps

1. Find the toolkit. It is the folder this plugin is installed from: `${CLAUDE_PLUGIN_ROOT}` is its `plugins/pg`, so the repository root is two levels up. If that is not set, read `installLocation` of the `pg-toolkit` entry in `~/.claude/plugins/known_marketplaces.json`. Confirm the root is a git repository with `.claude-plugin/marketplace.json`, then read its `CLAUDE.md` (the Families section above all), `README.md` and two or three skills in `plugins/*/skills/` for structure and tone.
2. Work in a new worktree, never in that folder: it is the live install and may have another branch checked out. `git -C <root> fetch origin`, then `git -C <root> worktree add <temp dir>/pg-toolkit-<branch> -b <branch> origin/main`. Branch: `feat/<command-name>`, or `feat/<first>-and-<second>` for two, or `feat/new-commands-<topic>` for more.
3. Split the argument into commands, one per distinct job. For each draft:
   - its goal, paraphrased in your own words: what it does, from what input, with what result, and what it changes or sends;
   - its family, picked by the rules in the Families section of `CLAUDE.md`: name the command's main object of work, match it against each family's "here" and "not here" lines, and on a tie take the family of the commands it hands over to or is started from. Give the reason in one line;
   - when no family fits: `pg`, plus the family it might start, recorded under "Family candidates". Propose a new family instead only when the rules allow it (at least three commands, existing or planned, with one object of work no family covers): its name `pg-<word>`, its "here" and "not here" lines, and which existing commands would move into it;
   - a short kebab-case name that does not clash with an existing folder in any `plugins/*/skills/`;
   - the argument it takes (`argument-hint`).
4. Show the drafts as `/<family>:<name>` and ask the user to confirm each name, each family and whether the paraphrase matches what they meant. A new family, or moving existing commands into one, needs its own explicit yes. Write nothing until they answer. Take their corrections and show the changed draft again until all are accepted. If something essential is still unclear, such as what the command may change or send, ask it here, one question at a time, with your recommended answer.
5. From the accepted drafts, decide the rest: a description that says what the command does and when to use it, so it triggers on the right requests, and its steps, reads, writes and side effects. Record the decisions you make for the pull request.
6. When a new family was accepted, create its plugin first: `plugins/<family>/.claude-plugin/plugin.json` copied from another plugin with its own name, description and keywords and the same version; an entry in `.claude-plugin/marketplace.json`; its line in the Families section of `CLAUDE.md` (and remove it from "Family candidates"); a section headed with the family name in backticks, with a Commands table, in the README, and the family in the README Install list. Moving an existing command renames it: say so in the changelog with an "After updating" note.
7. Write `plugins/<family>/skills/<name>/SKILL.md` the way the existing skills are written: frontmatter (`name` equal to the folder, `description`, `argument-hint`), a `# /<family>:<name> <args>` heading, a short intro when needed, numbered `## Steps`, and `## Rules`. Plain, short English. A step that offers a command of another family offers it only when that plugin is installed, and the command still works without it.
8. Keep each command generic, because the repository is public:
   - no people, clients, employers, internal systems, emails, tokens or paths from other projects; examples use made-up names;
   - it works in any repository and reads project facts from the project;
   - it names outside tools by capability ("a connected Slack integration", "`gh`") and says what to do when one is missing;
   - actions that send, publish, push, deploy or delete wait for the user's explicit yes, unless the description asks otherwise.
   A command that also needs an agent, hook or template follows `CLAUDE.md`; hook changes are test-first.
9. Update the docs: a row per command in its family's table in the README "Commands" section, the counts in the README "Check it" line when the command is in `pg-dev`, and one line per command in `CHANGELOG.md` under `## Unreleased`, starting with the family (`pg-idea: ...`; add that heading above the latest release if it is missing). Then add the release commit, `chore: release x.y.z`, as the last commit of the branch (see Versioning in `CLAUDE.md`).
10. Run `scripts/check.sh` in the worktree and fix what fails. Then read the whole diff once more for anything step 8 forbids.
11. Commit a new family on its own first (`feat(skills): add the <family> family`), then one command at a time, its skill with its README and CHANGELOG lines: `feat(skills): add /<family>:<name>`.
12. Push the branch (`git push -u origin <branch>`) and open a pull request to `main` with `gh pr create --base main`: what each command does and why it is in its family, an example call for each, the decisions you made in step 5, and the checks that passed. Running this command is the go-ahead for this push and pull request; nothing else is pushed, and nothing is merged.
13. Remove the worktree (`git -C <root> worktree remove <path>`); the branch stays. Report the pull request link and the new commands. They become available in a new session once the pull request is merged and the toolkit folder is on the updated `main`; a command in a family the user has not installed needs `claude plugin install <family>@pg-toolkit` first, so say so. Remind the user that, after the merge, the release commit needs its tag and GitHub release, and offer to do both as `CLAUDE.md` describes.

## Rules

- Change only what the new commands need. Ideas for other commands, and families that look worth creating later, go into the report as suggestions.
- Never create a family, or move an existing command, without the user's explicit yes in step 4.
- Without `gh` or a remote, stop after the commits and give the user the branch name and the commands to push and open the pull request.
