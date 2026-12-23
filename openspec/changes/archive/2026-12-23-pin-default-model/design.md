# Design

## Context

`home/private_dot_claude/modify_settings.json` builds `~/.claude/settings.json` from the tracked
base and keeps only the live `autoMode` block (see proposal.md, Why). `/model` and `/effort` write
`model` and `modelSettings` to the live file. Claude Code saves effort per model, and for this model
it ignores a top-level `effortLevel` in user settings
([model configuration](https://code.claude.com/docs/en/model-config)).

## Goals / Non-Goals

**Goals:**

- An apply gives a machine the default model and its effort level.

**Non-Goals:**

- Keeping a model or effort choice made on one machine across an apply.
- Overriding what a project's settings, `--model`, `--effort` or an environment variable select.

## Decisions

- **Full model ID, not the `sonnet` alias.** Effort is saved under a model ID, so an alias that moves
  to a newer model would leave that model without the saved level. The alias would pick up new
  releases by itself, but the request names Sonnet 5.6.
- **Set both values in the base, do not keep the live ones.** Carrying `modelSettings` over from the
  live file, as is done for `autoMode`, would leave a new machine without the effort level. These
  values are not private, so they can be tracked.
- **No change to the modify script.** It already writes the base as it is.

## Risks / Trade-offs

- [A `/model` or `/effort` choice on a machine is reset by the next apply] → Change the base to keep
  it. The README says where.
- [`bin/sync-dotfiles` copies a temporary choice from the live file into the base] → The new test
  fails, and the git diff shows the change.
- [A newer Sonnet is not picked up] → Edit the model ID and its effort level together.

## Migration Plan

Run `chezmoi apply ~/.claude/settings.json` on each machine. To roll back, revert the commit and
apply again.
