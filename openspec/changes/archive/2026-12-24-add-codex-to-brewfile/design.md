# Design

## Context

The Brewfile is a snapshot written by `brew bundle dump`: it records what is installed, so a line
added or removed by hand does not last. See proposal.md for the motivation.

## Goals / Non-Goals

**Goals:** the Brewfile carries Codex, and a test keeps it there.

**Non-Goals:** configuring Codex.

## Decisions

- **Homebrew cask, not npm.** It needs no particular Node version, and `brew bundle install
  --upgrade` already keeps casks current.
- **The test requires `codex` and `openai.chatgpt` only.** `openai.codex-audio` follows from the
  extension pack, so a test for it would break if OpenAI changed the pack.
- **`config.toml` is not tracked here.** The ChatGPT desktop app also writes to it, including paths
  under this user's home folder. Tracking it needs a merge like the one for Claude Code's
  `settings.json`, which is a change of its own.

## Risks / Trade-offs

- A later `brew bundle dump` on a machine without Codex drops the lines → the test fails.
