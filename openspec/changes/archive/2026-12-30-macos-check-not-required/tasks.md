# Tasks

The change is a GitHub setting, so the failing check is a query of the live ruleset rather than a
Minitest test.

## 1. Ruleset

- [x] 1.1 Save `gh api repos/Y-O-W/dotfiles/rulesets/26270217` to a temporary file and verify that its required checks still include `test (macos-latest)`
- [x] 1.2 Write the ruleset back without that context, and verify that a diff against the saved copy shows only that entry and `updated_at`
- [x] 1.3 Verify on this change's pull request that `test (macos-latest)` still starts or queues, and that `gh pr checks <number> --required` does not list it

## 2. Check

- [x] 2.1 Run `bundle exec rake` and verify that it passes

## Workflow follow-up

- Archive the change in its pull request, and reword the Purpose of `shell-script-testing`, which says a failing script is caught before it is merged.
- Tick, correct and comment #155 and #65 with the pull request, and add `Closes #155`.
