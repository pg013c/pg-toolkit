---
name: autopilot
description: Take one feature whose spec is approved from wherever it stands to an open pull request without asking anything - plan if missing, every tdd step, review, its own triage of the findings, ship, push and pull request - recording every decision it made for the human in the feature's documents, and speaking only when it stops or when the pull request is ready. Use when the spec (and maybe the plan) is agreed and you want the rest done unattended; for a whole PRD use /pg-dev:build --autopilot.
argument-hint: "[F-xx]"
---

# /pg-dev:autopilot [F-xx]

Runs the rest of the pg workflow for one feature on its own. The human's approval of the spec is the last gate they pass by hand; running this command is their go-ahead for every later gate, for the push and for the pull request. The stage skills do the work, read from this skill's sibling folders (`../plan/SKILL.md`, `../tdd/SKILL.md`, `../review/SKILL.md`, `../ship/SKILL.md`). Where a stage skill asks the human, autopilot answers with its own recommendation and records it.

## Steps

1. Find the feature: the argument, or the `F-xx` in the current branch name (`feat/F-xx-<name>`). Without either, stop and say which features have an approved spec.
2. Check before starting, and stop with the reason if any fails:
   - `.pg/` exists and `CLAUDE.md` has the pg workflow section with the check command and main branch (if not, suggest `/pg-dev:init`);
   - `spec.md` is approved by the human, not by autopilot. A draft spec stops here: the spec is the one thing autopilot never decides;
   - the working tree is clean and the feature branch is checked out.
3. Say in one line what will happen: the stages left, and that it ends with a pull request and never merges. Then work without further messages.
4. Work out where the feature stands from its documents and the backlog status, and continue from there:
   1. **Plan.** No approved `plan.md`: follow `/pg-dev:plan`. Approve it yourself when every acceptance criterion maps to a step and no step needs a decision from the stop list below.
   2. **TDD.** For each unchecked step, follow `/pg-dev:tdd F-xx <step>`: a red commit, then a green commit.
   3. **Review.** No `review.md` for the current state of the branch: follow `/pg-dev:review F-xx`, with the `pg-dev:reviewer` agent in a fresh context as that skill requires.
   4. **Triage.** Decide each finding without a decision: `blocker` and `major` are `fix`; `minor` is `fix` when it is small and inside the feature, otherwise `backlog` with a backlog entry; `note` needs no action; `reject: <reason>` only when you checked the cited code and the finding is wrong. Each `fix` goes through `/pg-dev:tdd F-xx <finding>`. After the fixes, run the review once more; a second round with new `blocker` or `major` findings stops autopilot.
   5. **Ship.** Follow `/pg-dev:ship F-xx`, without its question before pushing: push the branch and open the pull request. Without a remote, write `SUBMISSION.md` as the ship skill says.
5. Write every decision you took for the human into the document it belongs to, as `Approved on autopilot, <date>: <what was decided and why>`: the plan approval in `plan.md`, each triage decision in `review.md`. List them in the pull request description under "Decided on autopilot".
6. Report once, at the end: the pull request link, the decisions taken on autopilot, what went to the backlog, and what the human must do next (review and merge).

## Stops

Autopilot stops and reports instead of guessing when it meets:

- anything outside the workflow: sending messages, outside services, payments, deleting data, rewriting history;
- a decision that needs an ADR with real alternatives, a new dependency or service, or a change to the standards;
- a spec or plan that does not fit what the code turns out to need;
- a test that looks wrong, unless the spec states the expected behaviour plainly: then fix it in its own `test(...)` commit that says why, as the tdd skill requires;
- a failing check it cannot fix in one attempt;
- a second review round with new `blocker` or `major` findings.

A stop report says the stage, what happened, the decision needed with your recommended answer, and that running `/pg-dev:autopilot F-xx` again continues from the same place.

## Rules

- Never merge, rebase or force-push, even when `.pg/allow` permits it. Merging is the human's.
- No progress messages: the human hears from autopilot only at a stop or at the end. Keep the commits, documents and pull request complete enough to follow afterwards.
- The stage skills are the source of truth. When this skill and a stage skill differ, follow the stage skill, except for the questions autopilot answers itself.
- Never widen the scope beyond the spec. Anything else worth doing goes to the backlog and into the final report.
- Running it again resumes: finished stages are skipped, the rest continue from the documents and the plan's ticks.
