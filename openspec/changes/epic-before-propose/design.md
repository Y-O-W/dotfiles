# Design

## Context

See proposal.md for the motivation. `epic-handoff-nudge.py` runs on `UserPromptSubmit`, where it matches `/openspec-apply-change`, `/opsx:apply` and `/speckit.implement`, and on `PostToolUse` of `ExitPlanMode`. A skill the agent invokes itself submits no prompt, so the hook does not see it. The hook has no test. `link-changes-to-issues` adds the `change-tracking` spec and the rules this change extends.

## Goals / Non-Goals

**Goals:**
- The agent is reminded of the epic at the moment a change is proposed.
- The revision after a build is part of the instructions, here and through the skill in other repos.

**Non-Goals:**
- Blocking a proposal (owner, 2026-12-23).
- Checking that sub-issues were revised.

## Decisions

**The hook also runs on `PostToolUse` of `Skill`.** It reminds when the invoked skill is `openspec-propose`, which covers a proposal the agent starts. `UserPromptSubmit` alone would miss it. The prompt match changes from the apply commands to `/openspec-propose` and `/opsx:propose`; `/speckit.implement` stays.

**The hook stays Python.** Existing Python keeps its language. Its new test is Minitest and runs the script with a hook payload on standard input.

**The revision rule lives in three places, each for a different reader.** `AGENTS.md` states when: before the pull request is offered for merge. `operations.archive.guidance` in `openspec/config.yaml` states what, and arrives while the change is being finished, before the pull request exists. The skill carries both to other repos until #130 shares the config.

**A sub-issue that is no longer needed is closed after the merge.** Closing it earlier loses it if the pull request is rejected. Met work needs no such step: the pull request closes the issue.

**The skill keeps its other sources.** Only the OpenSpec entry moves; the SpecKit and plan mode handoffs are unchanged.

## Risks / Trade-offs

- The agent edits issues without being asked → a revision lists each in the epic comment, and GitHub keeps the edit history of an issue body.
- The agent adds a sub-issue without being asked while proposing → the proposal names it and the epic's roadmap gains its row.
- The hook stays silent once the skill has run in a session, and a change captured from explore mode starts no proposal → `spec-gate` still refuses a plan that names no issue (#138).
- A reminder can be ignored → accepted; it is not a control.

## Migration Plan

Merge after `link-changes-to-issues`. The owner runs `chezmoi apply`. Rollback: revert the pull request and apply again.
