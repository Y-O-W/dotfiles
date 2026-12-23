# Tasks

## 1. The gate requires the issue line

- [x] 1.1 Add an `Issue:` line to the plan in `test/spec_gate_repo.rb`, then write failing tests for every scenario under "A plan names its issue"; they fail, apart from the passing one
- [x] 1.2 Refuse a plan without the line in `lib/spec_gate/approval.rb` and `lib/spec_gate/signer.rb`; `bundle exec rake test` passes

## 2. Rules

- [x] 2.1 Write a failing test that `AGENTS.md` and `openspec/config.yaml` require the two lines and the update and comment
- [x] 2.2 Add the rules to `AGENTS.md`, the README and `openspec/config.yaml`; the test passes, and `openspec instructions apply` for a change shows the guidance
- [x] 2.3 In the `change-to-github-epic` skill, add how to file a new change under an existing epic and what to update and comment after implementation; a trial run on this change follows the new section without a question it should answer
- [x] 2.4 Run `bundle exec rake` and see it pass

## Workflow follow-up

- Archive the change in this pull request.
- Comment on #138 and #126 with the pull request, and tick what it meets.
- The owner runs `chezmoi apply` after merging.
