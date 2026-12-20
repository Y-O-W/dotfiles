# Design

## Context

`test/sandbox.rb` runs scripts with a `PATH` of stub tools followed by the caller's `PATH`, so `#!/usr/bin/env bash` picks whichever `bash` comes first. CI is a single `test` job on `ubuntu-latest`. See proposal.md for motivation.

## Goals / Non-Goals

**Goals:**

- One way to run tests, locally and in CI: `bundle exec rake`.

**Non-Goals:**

- New tests for scripts that have none (`protect-main`, `scan-staged-secrets`, `strip-ai-trailers`). They are `#!/bin/sh`.
- Linting zsh files or chezmoi templates.
- `bats`, `shfmt` or Homebrew bash.

## Decisions

**Pin bash with a link in the stubs directory.** `Sandbox#setup` links `bash` there to `/bin/bash`, so every sandboxed script gets it with no change to the tests. A test can still replace it with its own stub. Calling `/bin/bash script` in each test was rejected: it skips the shebang and is easy to forget.

**Run the whole suite on a matrix of `ubuntu-latest` and `macos-latest`**, with `fail-fast: false`. A separate macOS job running only the shell tests was rejected: it needs a list of test files that goes stale. The repo is public, so macOS runners cost nothing. This goes further than issue #65, which asks only for the shell tests on macOS.

**Assert the version in a test, not in the workflow.** The test expects 3.2 on macOS and 4 or later elsewhere, so it holds locally too.

**Lint from a Minitest test.** A list of the repo's shell scripts goes in `lib/conventions.rb`, which already lists repository files and reads shebangs. A file counts if its interpreter is `sh` or `bash`, or its name ends in `.sh` or `.bash` (sourced libraries). The test passes the same options as `lint-shell`. A `shellcheck` step in the workflow was rejected: it would not run locally, and it needs its own file list.

**Set the required checks by hand, after the first matrix run.** GitHub offers a check name only once it has run. The change is made with `gh api` and needs the owner's go-ahead.

## Risks / Trade-offs

- [`shellcheck` versions differ between Homebrew and the Ubuntu image] → Accept; a warning found by only one version is fixed or disabled with a reason.
- [`macos-latest` may not include `shellcheck`] → The workflow installs it when missing.
- [Only executed code paths are tested on 3.2] → Recorded limit.
- [A renamed job leaves a required check that never reports, blocking every merge] → Update the ruleset in the same sitting.
- [The admin bypass skips required checks] → Accept, as recorded in issue #65.

## Migration Plan

Merge the pull request after both runs pass, with the required checks added to the ruleset. To roll back, remove the required checks first, then revert the commit.
