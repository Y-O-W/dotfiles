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

### Requirement: A build's findings reach the open sub-issues
Before the pull request of a change is offered for merge, the agent SHALL check the open sub-issues of its epic against what was built and SHALL revise those the build affects, without asking. Its comment on the epic SHALL list every sub-issue it touched.

#### Scenario: All criteria already met
- **WHEN** a change meets every criterion of a later sub-issue
- **THEN** that issue gets a comment naming the test for each criterion, and the pull request closes it when it merges

#### Scenario: Some criteria already met
- **WHEN** a change meets only some criteria of a later sub-issue
- **THEN** those criteria are removed from it and a comment says so

#### Scenario: No longer needed
- **WHEN** a change makes a later sub-issue unnecessary
- **THEN** a comment says why, and the issue is closed as not planned only after the pull request has merged

#### Scenario: Affected by the build
- **WHEN** a changed interface, a new dependency or a refactor affects a later sub-issue
- **THEN** its body is updated and a comment says what changed

#### Scenario: Affected sub-issue already has a change
- **WHEN** an affected sub-issue has a proposed change
- **THEN** that change's plan is updated and the owner is asked to sign it again

#### Scenario: Nothing affected
- **WHEN** a build affects no later sub-issue
- **THEN** the comment on the epic says so

### Requirement: Missing work is finished or filed
Work a build shows to be missing SHALL be finished in the current change when the criteria of its issue need it, and otherwise filed as a new sub-issue of the same epic, in the backlog.

#### Scenario: Needed by the current criteria
- **WHEN** a criterion of the current issue cannot be met without the missing work
- **THEN** the work is done in the current change

#### Scenario: Outside the current criteria
- **WHEN** the missing work is not needed by any criterion of the current issue
- **THEN** a new sub-issue of the epic describes it

### Requirement: The epic stays true after a revision
After revising sub-issues, the agent SHALL correct the roadmap of the epic and the blocked-by links between its sub-issues.

#### Scenario: Sub-issue added or closed
- **WHEN** a revision adds a sub-issue or marks one to close
- **THEN** the epic's roadmap and the blocked-by links show it
