# script-dependency-lock Specification

## Purpose

Sets which library versions the Python skill scripts and their tests run with, so that a new library release changes nothing until a commit takes it in.

## Requirements

### Requirement: Python scripts run with locked libraries
Each tracked Python script that declares dependencies SHALL have a tracked lockfile beside it, and a run of the script through `uv` SHALL use the versions the lockfile records.

#### Scenario: A library has a new release
- **WHEN** a newer `pandas` is released and the script is run
- **THEN** it runs with the locked version

#### Scenario: A script has no lockfile
- **WHEN** a tracked Python script declares dependencies and has no lockfile
- **THEN** the test suite fails and names the script

#### Scenario: A script is deployed
- **WHEN** chezmoi deploys a locked script
- **THEN** its lockfile is deployed beside it

### Requirement: The tests use the lock and reject a stale one
The tests of a locked script SHALL run it with the locked versions, and SHALL fail without rewriting the lockfile when it no longer matches the script's declared dependencies.

#### Scenario: A dependency is edited without locking again
- **WHEN** a pull request changes a script's dependencies and leaves its lockfile unchanged
- **THEN** the test suite fails and the lockfile is not modified

### Requirement: A shared library is locked at one version
Where two lockfiles hold the same library, they SHALL record the same versions of it.

#### Scenario: Two scripts are locked at different times
- **WHEN** one lockfile records another `pandas` version than the other
- **THEN** the test suite fails and names the library
