# Proposal

## Why

The repository is public and meant as a starting point for others, but the work identity in the git
config named one organization. Others could not use it without editing files.

## What Changes

- The work organization and its email are asked for on `chezmoi init` and kept on the machine.
- The work git config is set up only when an organization is given.
- **BREAKING** for existing machines: the `emailMuhlert`-style data key is replaced by `workOrg`
  and `emailWork`, so `chezmoi init` has to run again.

## Capabilities

### New Capabilities

- `git-identity`: which commit email a repository gets.

### Modified Capabilities

None.

## Impact

`home/.chezmoi.toml.tmpl`, `home/dot_gitconfig.tmpl`, the work git config template,
`home/.chezmoiignore`, and the README. The previous work config file stays on a machine, unused.
