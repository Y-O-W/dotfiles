# Spec Delta

## ADDED Requirements

### Requirement: A plan names its issue
A change SHALL be signed, and SHALL cover a diff, only when its `proposal.md` holds a line `Issue: #<number>` or `Issue: <owner>/<repo>#<number>`. Whether that issue exists is not checked.

#### Scenario: Proposal names its issue
- **WHEN** a diff archives a signed change whose proposal holds `Issue: #12`
- **THEN** the change can cover the diff

#### Scenario: Signed change without an issue
- **WHEN** a diff archives a signed change whose proposal names no issue
- **THEN** the change does not cover the diff

#### Scenario: Approving without an issue
- **WHEN** `approve` names a change whose proposal names no issue
- **THEN** it refuses, says why and writes nothing
