# shared-preset Specification

## Purpose

Gives dotfiles and every other repository the same OpenSpec rules from one place, so a rule is written once and a repository adds only what is particular to it.

## Requirements

### Requirement: One preset holds the shared rules
The rules every repository shares SHALL be in one preset of dotfiles, named `spec-gate`. dotfiles SHALL use the preset through its own config and SHALL NOT repeat its rules there.

#### Scenario: Change created in dotfiles
- **WHEN** a change is created in dotfiles
- **THEN** it records the preset, and its instructions hold the rules of the preset followed by those of dotfiles

#### Scenario: Shared rule edited
- **WHEN** a rule of the preset is edited in dotfiles
- **THEN** the next instructions of dotfiles hold the edited rule without a second edit

### Requirement: The preset carries the change and issue rules
The preset SHALL ask a proposal to name its epic and issue, and SHALL guide applying and archiving to update and comment on them. Archiving SHALL also be guided to revise the open sub-issues of the epic.

#### Scenario: Proposal instructions
- **WHEN** an agent asks for the proposal instructions of a change that uses the preset
- **THEN** they ask for the lines `Epic: #<number>` and `Issue: #<number>`

#### Scenario: Archive instructions
- **WHEN** an agent asks for the archive instructions of such a change
- **THEN** they ask it to update the issue and epic and to revise the open sub-issues without asking

### Requirement: A failing test comes first where there is behaviour to test
The preset SHALL ask for each failing test before the task that implements it, where the change has behaviour to test.

#### Scenario: Change with behaviour
- **WHEN** tasks are written for a change that alters behaviour
- **THEN** the instructions ask for the failing test ahead of the code

#### Scenario: Nothing to test
- **WHEN** a change has no behaviour to test
- **THEN** the instructions do not ask for a test

### Requirement: Another repository can link the preset
A repository without a checkout of dotfiles SHALL be able to link the preset at a full commit hash of dotfiles.

#### Scenario: Linked at a commit
- **WHEN** a repository links `spec-gate` from dotfiles at a commit and creates a change
- **THEN** the change gets the rules of the preset at that commit, followed by the repository's own
