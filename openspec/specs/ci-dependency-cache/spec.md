# ci-dependency-cache Specification

## Purpose

Sets when CI's cache of downloaded packages is refreshed, so that a changed dependency is cached instead of being downloaded again on every run.

## Requirements

### Requirement: The Python package cache follows the declared dependencies
CI SHALL key its cache of Python packages on every tracked file that declares Python dependencies or locks their versions: a script's inline metadata, its lockfile, or the arguments a test passes to `uv`.

#### Scenario: A declared dependency changes
- **WHEN** a pull request edits the dependencies of a script or a test
- **THEN** CI uses a new cache key and saves the cache under it

#### Scenario: A locked version changes
- **WHEN** a pull request changes only a lockfile
- **THEN** CI uses a new cache key and saves the cache under it

#### Scenario: A new file declares dependencies
- **WHEN** a file that declares Python dependencies is not part of the cache key
- **THEN** the test suite fails and names the file

#### Scenario: A declaring file is moved or removed
- **WHEN** a pattern of the cache key matches no tracked file
- **THEN** the test suite fails and names the pattern
