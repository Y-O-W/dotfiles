# Spec Delta

## ADDED Requirements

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
