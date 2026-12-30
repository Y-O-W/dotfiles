# uv-setup Specification

## Purpose

Says where a machine set up from these dotfiles gets `uv`, so that one package manager installs and updates it.

## Requirements

### Requirement: The Brewfile installs uv
The tracked Brewfile SHALL list the `uv` formula.

#### Scenario: A new machine
- **WHEN** the packages in the tracked Brewfile are installed on a new machine
- **THEN** the `uv` formula is among them
