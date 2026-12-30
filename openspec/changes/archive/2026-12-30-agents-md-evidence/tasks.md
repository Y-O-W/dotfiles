# Tasks

## 1. Tests

- [x] 1.1 Write failing tests in `test/agent_instructions_test.rb`: `AGENTS.md` names `bundle install`, `bundle exec rake` and `bin/spec-gate check`
- [x] 1.2 Add failing tests: it names `home/` as the chezmoi source; its free-files statement names every folder of `SpecGate::GUARDED_FOLDERS`; it forbids pushing to `main` and merging past a failing check; it holds no `TODO`

## 2. Text

- [x] 2.1 Replace `AGENTS.md` with the proposed text in `design.md`
- [x] 2.2 Confirm `test/change_tracking_test.rb` passes unchanged

## 3. Finish

- [ ] 3.1 Workflow follow-up: tick, correct and comment the issue and epic with the pull request, and check the epic's open sub-issues
- [x] 3.2 End with `bundle exec rake`
