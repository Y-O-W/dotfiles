# Tasks

## 1. A name is used once

- [x] 1.1 In `test/spec_gate/approval_test.rb`, write failing tests for "Finished change edited since" and "Name used again"; `bundle exec rake test` shows them failing
- [x] 1.2 In `lib/spec_gate/approval.rb`, refuse a plan whose name the base's archive holds, replacing the content comparison; the approval tests pass
- [x] 1.3 In `test/spec_gate/signer_test.rb`, write a failing test that `approve` refuses an archived name and writes nothing
- [x] 1.4 Implement the refusal in `lib/spec_gate/signer.rb`; the signer tests pass

## 2. Finished approvals stay

- [x] 2.1 In `test/spec_gate_test.rb`, write failing tests for every scenario under "Finished approvals stay as they are"; they fail, apart from the newly archived one
- [x] 2.2 In `lib/spec_gate.rb`, stop exempting files of archive folders and waivers that are on the base; those tests pass
- [x] 2.3 In `test/spec_gate/approval_test.rb`, write a failing test that a waiver signed for one waiver deletion does not cover another
- [x] 2.4 Leave only added waiver files out of the fingerprint; the test passes

## 3. Documentation

- [x] 3.1 In the README's approval gate section, state that names are used once, that finished archives need approval, and that `spec-gate` is required only together with up-to-date branches; each statement matches the delta spec or design.md
- [x] 3.2 Note in `openspec/changes/archive/2026-12-23-add-spec-gate/design.md` that the admin bypass is kept; `openspec validate --all --strict` passes
- [x] 3.3 Run `bundle exec rake` and see it pass

## Workflow follow-up

- Archive the change in this pull request.
- Comment on #137 and #126 with the pull request, and tick what it meets.
- After merging, the owner marks `spec-gate` as required in `protect-main`, with "require branches to be up to date".
