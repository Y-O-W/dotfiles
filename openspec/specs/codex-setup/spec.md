# codex-setup Specification

## Purpose

Says what a machine set up from these dotfiles gets for working with the OpenAI Codex coding agent.

## Requirements

### Requirement: The Brewfile restores Codex
The tracked Brewfile SHALL list the Codex command-line tool and the Codex extension for VS Code, so
that installing from the Brewfile provides both.

#### Scenario: Command-line tool
- **WHEN** the packages in the tracked Brewfile are installed on a new machine
- **THEN** the `codex` cask is among them

#### Scenario: Editor extension
- **WHEN** the packages in the tracked Brewfile are installed on a new machine
- **THEN** the VS Code extension `openai.chatgpt` is among them
