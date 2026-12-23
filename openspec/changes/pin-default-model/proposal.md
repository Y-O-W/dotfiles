# Proposal

## Why

Sonnet 5.6 at high effort should be the default Claude Code model on every machine. The tracked
settings base names the moving alias `sonnet` and no effort level, so the effort saved on one
machine with `/effort` is removed by the next `chezmoi apply`.

## What Changes

- The tracked base names `claude-sonnet-5-6` instead of the alias `sonnet`. A newer Sonnet is then
  picked up only by editing the base, together with its effort level.
- The tracked base saves effort `high` for that model under `modelSettings`. A top-level
  `effortLevel` is not used, because Claude Code ignores it in user settings for this model.
- The README says where the default is set.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `claude-settings`: new sessions default to Sonnet 5.6 at high effort.

## Impact

`home/.chezmoitemplates/claude-settings.json`, `test/claude_settings_test.rb` and the README. The
terminal, the VS Code extension and the desktop app's Code tab read this file. Cloud sessions and
the Claude chat apps do not, and are outside this change.
