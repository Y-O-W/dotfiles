# dev-version-updates Specification

## Purpose

Sets what the command that updates pinned development tool versions records in the repository.

## Requirements

### Requirement: The version bump commit holds only the bumped files
When `update-dev-versions` commits, the commit SHALL contain only the version files that the run
changed. Changes to other files SHALL stay as they were, staged or not.

#### Scenario: Unrelated work is already staged
- **WHEN** another file is staged and the run bumps the Ruby pin
- **THEN** the commit contains only the Ruby version file and the other file is still staged
