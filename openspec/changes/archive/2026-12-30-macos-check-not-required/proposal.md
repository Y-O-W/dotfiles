# Proposal

Epic: #65
Issue: #155

## Why

`protect-main` requires the macOS CI run, and GitHub often has no arm64 runner for it: in 30
recent runs it was cancelled unstarted 15 times and waited about 5 or 10 minutes 7 times. Each
cancellation blocks a merge although nothing failed.

## What Changes

- The `protect-main` ruleset stops requiring `test (macos-latest)`.
- The macOS run stays in the workflow, on every pull request and every push to `main`.
- `test (ubuntu-latest)` and `spec-gate` stay required.
- **BREAKING**: a change that fails only on macOS or bash 3.2 can now be merged.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `shell-script-testing`: the macOS run no longer blocks a merge.

## Impact

- The GitHub ruleset `protect-main`, a repository setting outside the pull request.
- No code, workflow or `README.md` changes, so no `chezmoi apply` is needed.
- `bin/newrepo` is unaffected: the ruleset it writes requires only the spec gate.
