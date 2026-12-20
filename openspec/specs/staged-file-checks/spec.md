# staged-file-checks Specification

## Purpose

Sets how the checks that run before a commit find staged files, so that no file name hides a file from them.

## Requirements

### Requirement: The secret check covers every staged file name
`newrepo` SHALL refuse the first commit when a secret-looking file is staged, whatever characters
its path contains, and SHALL name the file.

#### Scenario: Secret under a non-ASCII folder
- **WHEN** `Schlüssel/server.p12` is staged for the first commit
- **THEN** `newrepo` fails, names that path and creates no commit

#### Scenario: Secret with a quote in its name
- **WHEN** a staged `.p12` file has a double quote in its name
- **THEN** `newrepo` fails and creates no commit

### Requirement: The shell lint covers every staged file name
The `lint-shell` hook SHALL check each staged shell script, whatever characters its path contains
other than a newline, including the naming and shebang rules for new scripts.

#### Scenario: Broken script with a non-ASCII name
- **WHEN** a staged script named `bin/prüfen` has a shellcheck warning
- **THEN** the hook blocks the commit and names `bin/prüfen`

#### Scenario: New script with a quote in its name breaks a naming rule
- **WHEN** a new executable script with a double quote in its name ends in `.sh`
- **THEN** the hook blocks the commit

### Requirement: The shell lint covers renamed scripts
The `lint-shell` hook SHALL check a renamed shell script like any other staged one, and SHALL apply
the naming and shebang rules for new scripts to its new name.

#### Scenario: Renamed and edited in one commit
- **WHEN** a script is renamed, gets a shellcheck warning and is staged
- **THEN** the hook blocks the commit and names the new path

#### Scenario: Renamed to a name that breaks a rule
- **WHEN** an executable script is renamed to a name ending in `.sh`
- **THEN** the hook blocks the commit
