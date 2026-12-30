# shell-script-testing Specification

## Purpose

Sets how the repository's shell scripts are checked on each supported bash version and for lint warnings, and which of those checks block a merge.

## Requirements

### Requirement: Tests run scripts with the system bash
A test that runs a `#!/usr/bin/env bash` script SHALL run it with `/bin/bash`, whatever other `bash` is on `PATH`.

#### Scenario: A newer bash is installed
- **WHEN** the tests run on macOS with another `bash` ahead of `/bin` on `PATH`
- **THEN** the scripts run under bash 3.2

### Requirement: CI tests both bash versions
CI SHALL run the test suite for every pull request on macOS with bash 3.2 and on Ubuntu with bash 4 or later.

#### Scenario: A script uses a bash 4 feature
- **WHEN** a pull request makes a tested script path use `mapfile`
- **THEN** the macOS run fails

#### Scenario: The macOS system bash is not 3.2
- **WHEN** `/bin/bash` on a macOS machine reports a version other than 3.2
- **THEN** the test suite fails

### Requirement: Every shell script is linted
The test suite SHALL run `shellcheck` at warning level on every `sh` and `bash` script in the repository. Chezmoi templates are exempt.

#### Scenario: A script with a warning
- **WHEN** a script that was committed with `--no-verify` has a `shellcheck` warning
- **THEN** the test suite fails and names the file

#### Scenario: A chezmoi template
- **WHEN** a shell script's name ends in `.tmpl`
- **THEN** the test suite does not lint it

### Requirement: A failing check blocks the merge
The `main` branch SHALL require the Ubuntu CI run to pass before a pull request is merged, and SHALL NOT require the macOS run. A repository admin's bypass is exempt.

#### Scenario: One run fails
- **WHEN** the Ubuntu run fails on a pull request
- **THEN** GitHub does not offer a normal merge

#### Scenario: The macOS run does not pass
- **WHEN** the macOS run is waiting, cancelled or failed and every required check has passed
- **THEN** GitHub offers a normal merge and the pull request still shows the macOS result
