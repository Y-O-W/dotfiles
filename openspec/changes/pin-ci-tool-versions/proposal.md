# Proposal: CI tools are pinned and script dependencies locked

Epic: #84
Issue: #158

## Why

The version policy says a runtime or a tool that decides a required check is pinned, and that
libraries go through a lockfile. CI takes `uv`, `python3` and `shellcheck` from whatever is newest or
preinstalled, pins Node only to a line, and the two Python skill scripts have no lockfile. A release
can change a required check with no commit and no diff to review.

## What Changes

- CI runs Python, Node, `uv` and `shellcheck` at an exact version named in `ci.yml`. Ruby is exact
  already. All runtimes are pinned exactly.
- The test suite fails on CI when a tool in use differs from its pin, or when a runtime pin names only
  a version line.
- Each Python script with dependencies gets a tracked lockfile, its tests run with the locked
  versions, and CI's package cache is keyed on the lockfiles.
- The Brewfile lists `uv`, and the standalone copy in `~/.local/bin` is removed from the Mac.
- The README's version policy names the recorded versions, and says that PostgreSQL stays on its
  major lines: Homebrew's formulae pick only the line.

## Capabilities

### New Capabilities

- `ci-tool-versions`: which versions of the runtimes and check tools CI runs.
- `script-dependency-lock`: which library versions the Python skill scripts and their tests run with.
- `uv-setup`: where a machine set up from these dotfiles gets `uv`.

### Modified Capabilities

- `ci-dependency-cache`: a lockfile counts as a file that declares dependencies.

## Impact

`.github/workflows/ci.yml`, `home/dot_Brewfile`, the two scripts of the `shopping-feed-audit` skill
(new `.py.lock` files beside them), tests under `test/`, new code under `lib/`, and `README.md`. The
Mac's `uv` moves from 0.11.26 to Homebrew's 0.14.0, which CI already runs.

Out of scope: OpenSpec's version (#87), the mechanism that raises pins (#88), checking versions
installed on the Mac (#89), and pinning Python or Node on the Mac, where no shared result is produced.
