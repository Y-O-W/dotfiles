# Tasks

## 1. System bash in tests

- [x] 1.1 Add `test/sandbox_test.rb`: the sandbox's `bash` is `/bin/bash`, and reports 3.2 on macOS and 4 or later elsewhere. Verify the test fails
- [x] 1.2 Link `/bin/bash` into the stubs directory in `Sandbox#setup` and verify 1.1 passes

## 2. Lint every script

- [x] 2.1 Add failing tests to `test/conventions_test.rb` for listing shell scripts: `sh` and `bash` shebangs and `.sh` libraries are listed; zsh, Ruby and `.tmpl` files are not. Verify they fail
- [x] 2.2 Add the listing to `lib/conventions.rb` and verify 2.1 passes
- [x] 2.3 Add a test that runs `shellcheck --severity=warning --external-sources` on each listed script and names the failing file. Verify it fails with a temporary broken script and passes once that is removed

## 3. CI and documentation

- [x] 3.1 Run the `test` job in `.github/workflows/ci.yml` on a matrix of `ubuntu-latest` and `macos-latest` with `fail-fast: false`, installing `shellcheck` when missing. Verify both runs pass on the pull request
- [x] 3.2 Describe the test flow in the README "Shell scripts" section, and update "Code in this repo" to say CI runs on both systems. Verify against the workflow
- [ ] 3.3 With the owner's go-ahead, require `test (ubuntu-latest)` and `test (macos-latest)` in the `protect-main` ruleset. Verify with `gh api repos/Y-O-W/dotfiles/rulesets/26270217`

## 4. Integration

- [x] 4.1 Verify `bundle exec rake` passes
