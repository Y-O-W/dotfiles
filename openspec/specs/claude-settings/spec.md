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

### Requirement: New sessions default to Sonnet 5.6 at high effort
The tracked base SHALL set `claude-sonnet-5-6` as the default model and `high` as its saved effort
level.

#### Scenario: A machine gets the settings
- **WHEN** `settings.json` is built from the tracked base
- **THEN** its model is `claude-sonnet-5-6` and the effort level saved for that model is `high`
