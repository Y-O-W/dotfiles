# Spec Delta

## ADDED Requirements

### Requirement: Finished approvals stay as they are
A diff that adds, edits or deletes a file in an archive folder that exists on the base, or that edits or deletes a waiver file that exists on the base, SHALL need approval for that file.

#### Scenario: Archived change edited
- **WHEN** a diff edits a file of a change archived on the base
- **THEN** the check fails and names the file

#### Scenario: Archived change deleted
- **WHEN** a diff deletes a change archived on the base
- **THEN** the check fails

#### Scenario: File added to an archived change
- **WHEN** a diff adds a file to an archive folder that exists on the base
- **THEN** the check fails

#### Scenario: Waiver deleted
- **WHEN** a diff deletes a waiver that exists on the base
- **THEN** the check fails, unless a signed waiver or change covers that deletion

#### Scenario: Newly archived change
- **WHEN** a diff adds only the files of an archive folder that is not on the base
- **THEN** the check passes

### Requirement: Approving refuses a used name
Approving SHALL refuse a change whose name an archived change already has.

#### Scenario: Name of a finished change
- **WHEN** `approve` names a change whose name is in the archive
- **THEN** it refuses, says why and writes nothing

## MODIFIED Requirements

### Requirement: Only files that cannot alter behaviour are exempt
A diff SHALL need no signature when each changed file is `LICENSE`, a `README.md`, a file inside a change folder or a waiver file, except as finished approvals require. Every other file SHALL need approval, so an instruction file for a new agent tool is covered without being named. A symlink or executable, and a `README.md` under a hidden, `skills`, `home` or `openspec` folder, SHALL NOT be exempt.

#### Scenario: Documentation only
- **WHEN** a diff changes only `README.md`
- **THEN** the check passes

#### Scenario: Agent instructions
- **WHEN** a diff changes only `AGENTS.md`, `CLAUDE.md`, a file under a `skills`, `.claude` or `.agents` directory, or a file under `home/`
- **THEN** the check fails

#### Scenario: Instruction file nobody has named
- **WHEN** a diff changes only a Markdown file other than a `README.md`, such as `GEMINI.md` or `docs/guide.md`
- **THEN** the check fails

#### Scenario: Lockfile only
- **WHEN** a diff changes only `Gemfile.lock`
- **THEN** the check fails

#### Scenario: File renamed into an exempt name
- **WHEN** a diff renames a file that is not exempt to an exempt name
- **THEN** the check fails

#### Scenario: Proposal only
- **WHEN** a diff adds only the files of a new change folder
- **THEN** the check passes

### Requirement: A signed plan covers a diff
A change SHALL cover a diff only when the diff archives it, no change of that name is archived on the base, and its plan carries a signature from a key allowed on the base. A change is therefore implemented and archived in one pull request, its approval is used once and its name is not used again. The plan is every file in the folder apart from the signature.

#### Scenario: Signed plan and its implementation
- **WHEN** a diff adds a signed change folder under `openspec/changes/archive/` and edits `lib/conventions.rb`
- **THEN** the check passes

#### Scenario: Signed change not archived
- **WHEN** a diff adds a signed change folder and edits `lib/conventions.rb` without archiving the change
- **THEN** the check fails

#### Scenario: Approved change waiting on the base
- **WHEN** a signed change sits unarchived on the base, and a diff ticks one of its tasks and edits `lib/conventions.rb`
- **THEN** the check fails

#### Scenario: Tasks ticked after signing
- **WHEN** the only edits to the plan since signing turn `- [ ]` into `- [x]` in `tasks.md`
- **THEN** the signature stays valid

#### Scenario: Plan edited after signing
- **WHEN** any other line of the plan changes after signing
- **THEN** the change does not cover the diff

#### Scenario: Signed change archived in the same diff
- **WHEN** the signed folder moves to `openspec/changes/archive/` in the diff
- **THEN** the signature stays valid

#### Scenario: Signature copied from a finished change
- **WHEN** a diff archives a copy of a change already archived on the base, signature included, under the same or another name
- **THEN** the change does not cover the diff

#### Scenario: Finished change edited since
- **WHEN** the base's archive of a change was edited, and a diff archives the folder as it was first signed
- **THEN** the change does not cover the diff

#### Scenario: Name used again
- **WHEN** a diff archives a newly signed change whose name is already archived on the base
- **THEN** the change does not cover the diff

#### Scenario: Approved change not touched
- **WHEN** a signed change exists on the base and the diff changes nothing in its folder
- **THEN** that change does not cover the diff
