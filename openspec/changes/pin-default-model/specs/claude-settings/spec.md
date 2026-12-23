## ADDED Requirements

### Requirement: New sessions default to Sonnet 5.6 at high effort
The tracked base SHALL set `claude-sonnet-5-6` as the default model and `high` as its saved effort
level.

#### Scenario: A machine gets the settings
- **WHEN** `settings.json` is built from the tracked base
- **THEN** its model is `claude-sonnet-5-6` and the effort level saved for that model is `high`
