# Spec Delta

## ADDED Requirements

### Requirement: The shell lint covers renamed scripts
The `lint-shell` hook SHALL check a renamed shell script like any other staged one, and SHALL apply
the naming and shebang rules for new scripts to its new name.

#### Scenario: Renamed and edited in one commit
- **WHEN** a script is renamed, gets a shellcheck warning and is staged
- **THEN** the hook blocks the commit and names the new path

#### Scenario: Renamed to a name that breaks a rule
- **WHEN** an executable script is renamed to a name ending in `.sh`
- **THEN** the hook blocks the commit
