---
name: build
description: Build what a PRD or requirements document describes, in one command - split it into features, then take each feature through the whole pg workflow (spec, plan, tdd step by step, review, ship) with every stage run by its own subagent on the Sonnet model, while the conversation coordinates and the human approves the split, each spec, each plan and each review triage. Use when you have a PRD for a repository that uses the pg workflow and want it built end to end. Not for compiling a project or fixing a broken build.
argument-hint: "<path to a PRD or requirements document, or the pasted text> [--autopilot]"
---

# /pg-dev:build <PRD> [--autopilot]

Runs the pg workflow for a whole PRD. The conversation is the coordinator: it starts subagents, keeps only their summaries, and brings every question and approval to the human. Each stage is done by the stage's own skill, read from this skill's sibling folders (`../spec/SKILL.md`, `../plan/SKILL.md`, `../tdd/SKILL.md`, `../ship/SKILL.md`).

The human approves at four gates: the feature split, each spec, each plan and each review triage. Pushing and opening a pull request waits for an explicit yes per feature. Nothing is merged.

## Autopilot

With `--autopilot`, and only after the human confirms it in reply to a one-line question that says what it means, the coordinator answers gates 1 to 4 itself with its own recommendation, and pushes and opens each pull request without asking. Each auto-approval is written into the document it approves (the split into `docs/backlog.md`, the others into `spec.md`, `plan.md` and `review.md`) as `Approved on autopilot, <date>: <the recommendation taken and why>`, so the human can review every decision afterwards. Autopilot still stops and asks for:

- anything outside the workflow: sending messages, outside services, payments, deleting data, rewriting history;
- a stage that stops on its own (a test that looks wrong, a spec or plan that does not fit, a failing check it cannot fix in one attempt);
- a decision that needs an ADR with real alternatives, a new dependency or service, or a change to the standards;
- a review finding of severity `blocker`, which it fixes rather than backlogs or rejects.

A wrong test found during green is fixed in its own `test(...)` commit that says why, as the stage skills require; the subagent may do that on autopilot only when the spec states the expected behaviour plainly. Merging stays with the human unless the project's `.pg/allow` lists `merge`. Autopilot lasts for this run only.

## Subagents

- Start every stage subagent with the Sonnet model (the Agent tool's `model` option). If the harness offers no model choice, use the default and say so once.
- One subagent at a time. Features run one after another: the TDD phase lives in one file per working tree, and later features often build on earlier ones.
- Each subagent gets only what its stage needs: the feature id, the path to the stage's skill, the PRD path and the sections that matter, the base branch, and the human's answers so far. Never the conversation that came before.
- Tell each subagent: "Read `<path>/SKILL.md` and follow it for F-xx. You cannot talk to the user. Where the skill asks a question or waits for approval, stop and return what you would show: the draft, the questions with your recommended answers, or the reason you stopped."
- A subagent cannot start another subagent, so the review stage, which needs the `pg-dev:reviewer` agent, is run by the coordinator. The reviewer keeps its own model.
- When the human answers, continue the same subagent if the harness allows it; otherwise start a new one with the draft's path and the answers.

## Steps

1. Check the repository: `.pg/` exists (if not, say so and suggest `/pg-dev:init`, then stop), `CLAUDE.md` has the pg workflow section with the check command and main branch, and the working tree is clean.
2. Read the PRD. A pasted PRD is saved to `docs/prd.md` and committed as `docs: add PRD` on the main branch after the human agrees; a path is used as it is.
3. Split. A subagent reads the PRD, `docs/backlog.md`, the README and the code the PRD touches, and proposes features. Each has the next free `F-xx` id, a short name, its goal in one or two sentences, the PRD sections it covers, and the features it depends on. Each must fit a one-page spec; a feature that would not is split further. List PRD requirements no feature covers, and what is left out on purpose.
4. **Gate 1.** Show the split as a table, in build order (dependencies first). Wait for approval. Take changes and show it again until it is approved.
5. For each feature, in build order:
   1. **Spec.** A subagent follows `/pg-dev:spec` with the id, the feature's goal and its PRD sections, and adds the feature's backlog row under that id if it is missing. Base branch: the main branch, or the branch of the feature it depends on (the last one when there are several). It returns the draft and its questions.
   2. **Gate 2.** Show the spec and the questions. Pass the answers back; the subagent finishes the spec, sets it approved and commits.
   3. **Plan.** A subagent follows `/pg-dev:plan`, including any ADR the plan needs, and returns the plan.
   4. **Gate 3.** Show the plan with its research and any ADR. Pass the human's changes back; on approval the subagent commits.
   5. **TDD.** For each unchecked step of the plan, a new subagent follows `/pg-dev:tdd F-xx <step>` and returns the step, both commit hashes and anything surprising. Report each step in one line. If a subagent stops (a test looks wrong, the plan or spec does not fit, the check fails), bring it to the human and continue only with their decision.
   6. **Review.** Run `/pg-dev:review F-xx` here in the conversation, with the feature branch's base as the range start: the reviewer agent, verification of every finding, `review.md`.
   7. **Gate 4.** Ask the human to decide each finding: `fix`, `backlog` or `reject: <reason>`. Each `fix` goes to a new subagent with `/pg-dev:tdd F-xx <finding>`.
   8. **Ship.** A subagent follows `/pg-dev:ship` up to the push: check command, every criterion proven, review resolved, docs updated and committed. Then ask the human before pushing. On yes, push and open the pull request against the feature's base branch, and note in it which pull request it builds on.
6. Report: a table of features with branch, pull request, status and what went to the backlog, plus the PRD requirements no feature covered.

## Rules

- Never skip a gate, even when the human says to keep going: a go-ahead covers the gate it answers. Only a confirmed `--autopilot` answers gates, and it records every answer.
- The stage skills are the source of truth. When this skill and a stage skill differ, follow the stage skill, except that subagents return to the coordinator instead of waiting.
- Keep the conversation small: summaries and paths, not file contents or tool output.
- Never rebase or force-push, and never merge unless autopilot is on and `.pg/allow` lists `merge`. Changes to a base branch after a dependent branch was cut are the human's call.
- Running it again with the same PRD resumes: features with backlog status `done` are skipped, the rest continue from their status and the plan's ticks.
