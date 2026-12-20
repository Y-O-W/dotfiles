# Tasks

## 1. Eval review page

- [x] 1.1 Add `test/generate_review_test.rb`: run `generate_review.py --static` on a workspace whose output holds the two spec strings; assert the embedded data line has no `<` and parses back to the original text. Verify it fails
- [x] 1.2 Escape `<` in `generate_html` and verify the test passes

## 2. Secret check in newrepo

- [x] 2.1 Add `test/newrepo_test.rb`: run `bin/newrepo --private --local-only` with stubbed `gh` and `openspec`, the `openspec` stub creating the secret files from the spec. Verify it fails
- [x] 2.2 Read NUL-separated paths in `check_staged_secrets` and verify the test and `shellcheck bin/newrepo` pass

## 3. Shell lint hook

- [x] 3.1 Add `test/lint_shell_test.rb`: stage the scripts from the spec in a temporary repository and run the hook; assert it blocks and names them, and passes a clean script. Verify it fails
- [x] 3.2 Read NUL-separated paths for both file lists in `lint-shell` and verify the test and `shellcheck` pass

## 4. Version bump commit

- [x] 4.1 Add `test/update_dev_versions_test.rb`: copy the script into a temporary repository with stubbed tools, stage an unrelated file and run it; assert the commit's files and that the other file is still staged. Verify it fails
- [x] 4.2 Commit by path in `bin/update-dev-versions` and verify the test and `shellcheck` pass

## 5. Integration

- [x] 5.1 Tick bugs 1, 2 and 8 in issue #104 and verify the checkboxes show as done
- [x] 5.2 End with `bundle exec rake` and verify it passes

## Workflow follow-up

- Run `chezmoi apply` for the hook and the viewer after the merge.
