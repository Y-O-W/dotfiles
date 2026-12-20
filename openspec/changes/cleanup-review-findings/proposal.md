# Proposal

## Why

Seven items in issue #104 are left: five cleanups and two findings in the eval review page. There,
values from run data are put into HTML unescaped. An eval's grading or benchmark file
can carry markup that the page then runs.
So can the spreadsheet preview: formatted cell text reaches the page as HTML, and cell links are
kept, including `javascript:` ones.

## What Changes

- The eval review page shows every value from grading and benchmark data as text.
- The spreadsheet preview shows cell text only. **BREAKING**: formatting within a cell and
  clickable links are no longer shown.
- The `autoMode` settings template takes the tracked base literally, without evaluating it.
- The pyenv and nvm setup is removed from `dot_zshrc` and `dot_zprofile`.
- The JSON compare and merge in `sync-dotfiles` move to Ruby in `lib/`.
- `audit()` in `feed_audit.py` is split by check area and reads each column once.
- `embed_file` in `generate_review.py` reads and encodes files in one place.

The last three change no behaviour.

## Capabilities

### New Capabilities

- `claude-settings`: how `~/.claude/settings.json` is built from the tracked base.

### Modified Capabilities

- `eval-review-viewer`: values from grading and benchmark data, and spreadsheet cells, are shown
  as text.

## Impact

- `skill-creator-plus/eval-viewer`: `viewer.html`, `generate_review.py`
- `home/private_dot_claude/modify_settings.json`, `home/dot_zshrc`, `home/dot_zprofile`
- `bin/sync-dotfiles`, new `lib/json_drift.rb`
- `shopping-feed-audit/scripts/feed_audit.py`
- Tests under `test/`. They also need `node` and `chezmoi`; CI gets a step that installs `chezmoi`.
- A machine with pyenv or nvm would no longer have them loaded by the shell.
