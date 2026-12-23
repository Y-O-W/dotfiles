# Proposal

Epic: #84
Issue: #139

## Why

Every CI run warns that no file matches the `setup-uv` cache patterns. The repo declares its Python dependencies in places those patterns do not cover, so the cache key ends in `no-dependency-glob` and changing a dependency does not refresh the cache.

## What Changes

- `.github/workflows/ci.yml` sets `cache-dependency-glob` to the audit scripts and the audit tests.
- A test fails when a file that declares Python dependencies is outside those patterns, or a pattern matches nothing.

Not in this change: picking up a new release of a dependency while no declaring file changes. That needs pinned versions, which is #84.

## Capabilities

### New Capabilities
- `ci-dependency-cache`: when CI's cache of downloaded packages is refreshed.

### Modified Capabilities

None.

## Impact

- Changed: `.github/workflows/ci.yml`
- Added: `test/ci_workflow_test.rb`
