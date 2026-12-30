# Tasks

## 1. Preset

- [x] 1.1 Add failing Minitest tests in `test/shared_preset_test.rb`: in a temporary project with the repository's preset and config, a new change records `preset: spec-gate`, and its instructions hold the shared rules followed by those of dotfiles
- [x] 1.2 Change `test/change_tracking_test.rb` to read those instructions instead of `config.yaml`, failing until the preset exists
- [x] 1.3 Add `presets/spec-gate.yaml`
- [x] 1.4 Link it by path in `openspec/config.yaml` and remove the rules that moved

## 2. Trial

- [ ] 2.1 Ask the owner before pushing the branch
- [ ] 2.2 In a temporary folder, link `spec-gate` from GitHub at the branch commit and confirm that a new change gets its rules

## 3. Documentation

- [x] 3.1 Document in `README.md` how another repository links the preset and raises it, and that linking it does not switch the gate on

## 4. Finish

- [ ] 4.1 Workflow follow-up: tick, correct and comment the issue and epic with the pull request, and check the epic's open sub-issues
- [ ] 4.2 End with `bundle exec rake`
