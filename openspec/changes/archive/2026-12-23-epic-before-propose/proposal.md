# Proposal

Epic: #126
Issue: #142

## Why

The epic and its sub-issues are to exist before a change is proposed, so that proposing checks an issue a second time, and what a build teaches is to reach the sub-issues still open. Today the skill and its reminder hook start the epic after proposing, and nothing asks for later sub-issues to be revised.

## What Changes

- `change-to-github-epic` creates the epic and sub-issues for OpenSpec work from a user story and an exploration, with no change folder.
- The reminder hook fires when a change is proposed instead of when it is applied, also when the agent starts the proposal itself. It still never blocks.
- `AGENTS.md`, `openspec/config.yaml` and the skill require revising the open sub-issues after a build.
- The agent may revise and add sub-issues of an existing epic without asking. Creating an epic still needs confirmation.

Not in this change: the `AGENTS.md` template (#130), a reminder when a pull request is marked ready, and any check that the revision happened. The SpecKit and plan mode handoffs stay as they are.

## Capabilities

### New Capabilities
- `epic-handoff`: when the epic and sub-issues of OpenSpec work are created, and how the agent is reminded of them.

### Modified Capabilities
- `change-tracking` (added by #138): the findings of a build also reach the open sub-issues.

## Impact

- Changed: `home/private_dot_claude/hooks/executable_epic-handoff-nudge.py`, `home/.chezmoitemplates/claude-settings.json`, `home/private_dot_claude/skills/change-to-github-epic/` (`SKILL.md` and `references/epic-writing.md`), `AGENTS.md`, `openspec/config.yaml`, `README.md`
- New: `test/epic_handoff_nudge_test.rb`
- Comes after `link-changes-to-issues` (#138), which changes the same skill and rule files.
- The hook, settings and skill are deployed to `$HOME`, so they take effect in every repo after `chezmoi apply`.
