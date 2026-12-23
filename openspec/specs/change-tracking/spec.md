# change-tracking Specification

## Purpose

Keeps each OpenSpec change and its GitHub epic and issue saying the same thing, from the proposal to the merged pull request.

## Requirements

### Requirement: Every change has an epic and an issue
A proposal SHALL name its epic with a line `Epic: #<number>` and its issue with a line `Issue: #<number>`. The issue SHALL be a sub-issue of that epic.

#### Scenario: Change proposed
- **WHEN** an agent proposes a change that has no issue yet
- **THEN** the issue is created under its epic and the proposal names both

### Requirement: An implemented change updates its issue and epic
Before the pull request of a change is offered for merge, the agent SHALL tick what the change met on the issue, correct the issue and epic where the build differs from them, and comment on both with the pull request. Verifying, syncing and archiving SHALL NOT be enough to call a change finished.

#### Scenario: Change implemented and archived
- **WHEN** a change has been implemented and archived in a pull request
- **THEN** its issue and its epic each have a comment naming that pull request

#### Scenario: Build differs from the issue
- **WHEN** the specs of a change differ from the criteria on its issue
- **THEN** the issue is corrected to match the specs, and the comment says what changed

#### Scenario: Issue completed
- **WHEN** the change meets every criterion left on its issue
- **THEN** the pull request closes the issue when it merges
