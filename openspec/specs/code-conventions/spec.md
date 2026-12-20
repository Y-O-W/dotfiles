# code-conventions Specification

## Purpose

Sets which languages code in this repository may be written in, and that library code is tested.

## Requirements

### Requirement: New code is Ruby or shell
New code in the repository SHALL be Ruby, or shell (sh, bash, zsh) for what runs on the machine.
The environment's configuration, data and document files SHALL be accepted. Another language SHALL
only be used if Ruby can't do the job, with the file and reason listed in `test/exceptions.txt`.

#### Scenario: A file in another language
- **WHEN** a file is added with another language's extension or shebang
- **THEN** the test suite fails and names the file

#### Scenario: A shell script or environment file
- **WHEN** a shell script, a tool configuration or a document is added
- **THEN** the test suite accepts it

#### Scenario: Ruby can't do the job
- **WHEN** the file is listed in `test/exceptions.txt` with a reason
- **THEN** the test suite accepts it

### Requirement: Library code has a Minitest test
Every `lib/<path>.rb` SHALL have a test at `test/<path>_test.rb`.

#### Scenario: Library file without a test
- **WHEN** a file is added under `lib/` with no matching test file
- **THEN** the test suite fails and names the file
