# claude-settings Specification

## Purpose

Sets how the Claude Code settings file on a machine is built from the base tracked in this repository.

## Requirements

### Requirement: The tracked base is taken literally
The built `settings.json` SHALL contain the values of the tracked base as written. Text that looks
like template syntax SHALL NOT be evaluated.

#### Scenario: A value containing braces
- **WHEN** a value in the tracked base contains `{{ .chezmoi.homeDir }}`
- **THEN** the built file contains that text unchanged
