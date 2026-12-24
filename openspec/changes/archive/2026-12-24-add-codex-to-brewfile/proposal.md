# Proposal

Epic: #145
Issue: #146

## Why

The Codex CLI and its VS Code extension are installed on this machine, but a new machine restores
only what the Brewfile lists. Without these lines Codex would be missing there, and
`bin/update-dev-versions` would not upgrade the CLI.

## What Changes

- `home/dot_Brewfile` lists the `codex` cask and the `openai.chatgpt` VS Code extension.
- The snapshot also records `openai.codex-audio`, which `openai.chatgpt` installs as part of its
  extension pack.
- The README's editor section lists the Codex extension.

Out of scope: `~/.codex/config.toml` (sign-in storage, permissions), `~/.codex/AGENTS.md` and the
ChatGPT desktop app.

## Capabilities

### New Capabilities

- `codex-setup`: what a machine set up from these dotfiles gets for working with Codex.

### Modified Capabilities

None.

## Impact

`home/dot_Brewfile`, a new `test/brewfile_test.rb` and the README. The next `chezmoi apply` runs
the package script again, because the Brewfile changed.
