# git-identity Specification

## Purpose

Sets which commit email a repository on this machine gets.

## Requirements

### Requirement: Repositories of the work organization use the work email
When a work organization is configured on the machine, repositories under
`~/Developer/work/<organization>/` SHALL commit with the work email, and all others with the
personal email.

#### Scenario: A repository under the work organization
- **WHEN** the organization is `acme` and a repository lies under `~/Developer/work/acme/`
- **THEN** its commit email is the work email

#### Scenario: A repository elsewhere
- **WHEN** a repository lies outside that folder
- **THEN** its commit email is the personal email

### Requirement: The work identity is optional
Without a configured work organization, no work identity SHALL be set up.

#### Scenario: No organization given
- **WHEN** the organization is left empty
- **THEN** the git config includes no work file and none is created
