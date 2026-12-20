# Spec Delta

## ADDED Requirements

### Requirement: A lookup that finds nothing doesn't end the run
When a version lookup finds nothing, `update-dev-versions` SHALL say which lookup it was, leave that
pin unchanged and carry on with the remaining steps.

#### Scenario: The pinned Ruby line is no longer listed
- **WHEN** `rbenv install -l` lists no version of the pinned minor line
- **THEN** the run says so, keeps the pin and continues with the Homebrew step

#### Scenario: No PostgreSQL version is found
- **WHEN** the Homebrew search returns no PostgreSQL version
- **THEN** the run says so and continues
