# dev-version-updates Specification

## Purpose

Sets what the command that updates pinned development tool versions records in the repository, and how
it behaves when a version lookup finds nothing.

## Requirements

### Requirement: The version bump commit holds only the bumped files
When `update-dev-versions` commits, the commit SHALL contain only the version files that the run
changed. Changes to other files SHALL stay as they were, staged or not.

#### Scenario: Unrelated work is already staged
- **WHEN** another file is staged and the run bumps the Ruby pin
- **THEN** the commit contains only the Ruby version file and the other file is still staged

### Requirement: A lookup that finds nothing doesn't end the run
When a version lookup finds nothing, `update-dev-versions` SHALL say which lookup it was, leave that
pin unchanged and carry on with the remaining steps.

#### Scenario: The pinned Ruby line is no longer listed
- **WHEN** `rbenv install -l` lists no version of the pinned minor line
- **THEN** the run says so, keeps the pin and continues with the Homebrew step

#### Scenario: No PostgreSQL version is found
- **WHEN** the Homebrew search returns no PostgreSQL version
- **THEN** the run says so and continues
