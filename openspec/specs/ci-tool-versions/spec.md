# ci-tool-versions Specification

## Purpose

Sets which versions of the runtimes and check tools CI runs, so that a new release changes a check's result only through a commit.

## Requirements

### Requirement: CI runs runtimes at exact versions
A tracked file SHALL name an exact version, not a version line, for Ruby, Python and Node, and CI SHALL run those versions on every operating system it tests.

#### Scenario: A new patch release appears
- **WHEN** a newer patch release of a runtime is published and no commit changes its pin
- **THEN** CI still runs the named version

#### Scenario: A pin names only a line
- **WHEN** a pull request pins a runtime to a version line such as `26`
- **THEN** the test suite fails and names the runtime

### Requirement: CI runs uv and shellcheck at exact versions
A tracked file SHALL name an exact version of `uv` and of `shellcheck`, and CI SHALL run those versions on every operating system it tests, whatever the runner image ships.

#### Scenario: The runner image ships another version
- **WHEN** the runner image has a `shellcheck` of another version preinstalled
- **THEN** CI runs the named version

#### Scenario: A new release appears
- **WHEN** a newer `uv` is released and no commit changes its pin
- **THEN** CI still runs the named version

#### Scenario: A download is not the recorded file
- **WHEN** a downloaded tool does not match its recorded checksum
- **THEN** the run fails before the tests start

### Requirement: CI fails when a tool differs from its pin
On CI, the test suite SHALL fail when the version of a pinned runtime or tool that a test would run differs from its pin.

#### Scenario: Another copy comes first on PATH
- **WHEN** a CI run finds a pinned tool of another version first on `PATH`
- **THEN** the test suite fails and names the tool, the pinned version and the one found

#### Scenario: A newer version on a developer's machine
- **WHEN** the tests run outside CI on a machine with a newer `uv`
- **THEN** they do not fail for that reason
