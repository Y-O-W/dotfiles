# Design

## Context

See proposal.md for the motivation. `astral-sh/setup-uv` caches by default on GitHub-hosted runners and hashes the files named in `cache-dependency-glob` into the key. A cache restored under an existing key is not saved again. The repo has no `pyproject.toml` or lockfile: `feed_audit.py` and `score_audit.py` carry inline metadata, and `test/feed_audit_test.rb` passes `--with` arguments.

## Goals / Non-Goals

**Goals:**
- No cache warning in CI.
- A dependency added later cannot be left out of the key unnoticed.

**Non-Goals:**
- Pinning Python dependencies.

## Decisions

**Name the declaring files in `cache-dependency-glob`:**

```
home/private_dot_claude/skills/*/scripts/*.py
test/*_audit_test.rb
```

Rejected: `enable-cache: false`, which silences the warning but downloads the packages on every run. Rejected: adding lockfiles with `uv lock --script`, which pins versions and belongs to #84.

**A Minitest test reads the patterns from `ci.yml`.** It compares them with the tracked files that hold a `# /// script` block or pass `--with` to `uv`. Its own source must not count as a declaration.

## Risks / Trade-offs

- Any edit to a matched file gives a new key → one extra cache save.
- The input replaces the action's default patterns, so a later `pyproject.toml` or `uv.lock` is not hashed → whoever adds one adds its pattern.
- The test knows only the two ways of declaring used today → a third way needs a test update.
