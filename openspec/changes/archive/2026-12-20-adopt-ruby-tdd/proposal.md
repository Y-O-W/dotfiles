## Why

The repo has Bash, sh and Python scripts, no tests and no written specs. New code needs one
language and one workflow.

## What Changes

- New code is Ruby or shell, developed test-first with Minitest, from an OpenSpec spec.
- A convention test and CI enforce this. Existing Python is grandfathered, not rewritten.

## Capabilities

### New Capabilities

- `code-conventions`: the language, test and spec rules for code in this repo.

### Modified Capabilities

None.

## Impact

Adds `Gemfile`, `Rakefile`, `lib/`, `test/`, `openspec/`, `AGENTS.md` and a CI workflow. Nothing
under `home/` changes, so `chezmoi apply` is unaffected.
