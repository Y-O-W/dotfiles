# Tasks

## 1. The reminder moves to propose

- [x] 1.1 Write `test/epic_handoff_nudge_test.rb` with a test for every scenario under "A reminder fires when a change is proposed", and one that the tracked settings run the hook on `Skill`; the tests for new behaviour fail
- [x] 1.2 Change the hook and `home/.chezmoitemplates/claude-settings.json`, and the hook's line in the README; the tests pass, and a session that invokes `openspec-propose` itself shows the reminder

## 2. The skill

- [x] 2.1 Write a failing test that the skill's description hands off OpenSpec work after exploring, not before apply
- [x] 2.2 Update `SKILL.md`, `references/epic-writing.md` and the skill's version for the other `epic-handoff` requirements; the test passes, and a trial draft from a user story, with nothing created, needs no question the skill should answer

## 3. The revision rule

- [x] 3.1 Write a failing test that `AGENTS.md` and `openspec/config.yaml` require revising the open sub-issues after a build
- [x] 3.2 Add the rule to `AGENTS.md`, the README and `openspec/config.yaml`, and to the skill; the test passes, and `openspec instructions archive` for a change prints the guidance
- [x] 3.3 Run `bundle exec rake` and see it pass

## Workflow follow-up

- Archive the change in this pull request.
- Comment on #142 and #126 with the pull request, tick what it meets and revise the open sub-issues.
- The owner runs `chezmoi apply` after merging.
