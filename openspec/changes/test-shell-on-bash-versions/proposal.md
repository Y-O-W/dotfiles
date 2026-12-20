# Proposal

## Why

The repo's shell scripts must run on bash 3.2, but CI runs only on Ubuntu (bash 5), so 3.2 breakage passes it. CI also runs no `shellcheck` over the repo's scripts, and a red pull request can still be merged. See issue #65.

## What Changes

- Tests run shell scripts with the system `/bin/bash`, whatever other `bash` is on `PATH`: 3.2 on macOS, 5 on Ubuntu.
- The test suite runs `shellcheck` on every tracked shell script.
- CI runs the test suite on macOS as well as Ubuntu.
- The `protect-main` ruleset requires both CI runs to pass before a merge.
- The README "Shell scripts" section describes how scripts are tested.

## Capabilities

### New Capabilities

- `shell-script-testing`: which bash versions the repo's shell scripts are tested on, how they are linted, and what a failure blocks.

### Modified Capabilities

None.

## Impact

- `test/sandbox.rb`, `lib/conventions.rb` and their tests.
- `.github/workflows/ci.yml`: a second runner, so the check names change.
- The GitHub ruleset `protect-main`, a repository setting outside the pull request.
- `README.md`. Nothing under `home/` changes, so no `chezmoi apply` is needed.
- No new dependency in the Brewfile.
