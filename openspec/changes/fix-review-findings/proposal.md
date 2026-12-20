# Proposal

## Why

A code review (issue #104, bugs 1, 2 and 8) found three places where a script does something its
user wouldn't expect: the eval review page can run markup taken from an eval output, files with
non-ASCII names slip past the secret and shell checks, and the version bump commit picks up
unrelated staged work.

## What Changes

- The eval review page treats all embedded run data as data, whatever it contains.
- `newrepo`'s secret check and the `lint-shell` hook see staged paths under their real names.
- `update-dev-versions` commits only the files it changed. Anything staged before the run stays staged.

## Capabilities

### New Capabilities

- `eval-review-viewer`: how the eval review page embeds run data.
- `staged-file-checks`: how the checks before a commit read the list of staged files.
- `dev-version-updates`: what the version update command commits.

### Modified Capabilities

None.

## Impact

- `home/private_dot_claude/skills/skill-creator-plus/eval-viewer/generate_review.py`
- `bin/newrepo`, `home/dot_git-hooks/executable_lint-shell`
- `bin/update-dev-versions`
- New Minitest tests under `test/`. They run `python3` and `shellcheck`.
- No new gems, no breaking changes.
