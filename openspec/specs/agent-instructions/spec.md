# agent-instructions Specification

## Purpose

Says what `AGENTS.md` must tell an agent that it cannot work out from the code, and keeps those
statements true to what the repository enforces.

## Requirements

### Requirement: The instructions name the commands
`AGENTS.md` SHALL name the command that installs what the tests need, the command that checks the repository and the command that lists the files needing approval.

#### Scenario: An agent looks for the commands
- **WHEN** `AGENTS.md` is read
- **THEN** it names `bundle install`, `bundle exec rake` and `bin/spec-gate check`

### Requirement: The instructions say where a deployed file is changed
`AGENTS.md` SHALL say that `home/` is the chezmoi source and that a deployed file is changed there, not in `$HOME`.

#### Scenario: An agent is asked to change a shell setting
- **WHEN** `AGENTS.md` is read
- **THEN** it names `home/` as the place to change a deployed file

### Requirement: Free files are described as the gate decides them
What `AGENTS.md` calls free to change without a plan SHALL name every folder in which the gate does not exempt a `README.md`.

#### Scenario: The gate guards another folder
- **WHEN** a folder is added to the gate's guarded folders and `AGENTS.md` does not name it
- **THEN** the tests fail

### Requirement: The instructions protect main
`AGENTS.md` SHALL tell the agent never to push to `main` and never to merge past a failing check.

#### Scenario: An agent meets a failing check
- **WHEN** `AGENTS.md` is read
- **THEN** it forbids both pushing to `main` and merging past a failing check
