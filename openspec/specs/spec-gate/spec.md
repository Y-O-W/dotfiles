# spec-gate Specification

## Purpose

Decides which changes may reach `main`: those that cannot alter behaviour, and those the owner has signed for.

## Requirements

### Requirement: Every other change needs the owner's signature
The check SHALL compare a head commit with its merge base and SHALL fail, naming each file that needs approval, unless every changed file is exempt, a signed change covers the diff or a signed waiver covers it. It SHALL fail whenever it cannot reach a decision.

#### Scenario: Code change without a change folder
- **WHEN** a diff edits `lib/conventions.rb` and carries no signed change or waiver
- **THEN** the check fails and names `lib/conventions.rb`

#### Scenario: Base commit cannot be read
- **WHEN** the base ref does not exist
- **THEN** the check fails with the reason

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

### Requirement: Main specs change only through an archive
A change to `openspec/specs/<capability>/` SHALL pass only when the same diff archives a signed change that holds a delta for that capability, or when a waiver covers the diff.

#### Scenario: Spec edited by hand
- **WHEN** a diff edits a main spec and archives no change with a delta for it
- **THEN** the check fails, even if a signed change covers the other files

#### Scenario: Archive updates the spec
- **WHEN** a diff archives a signed change with a delta for `spec-gate` and updates `openspec/specs/spec-gate/spec.md`
- **THEN** the check passes

### Requirement: A signed waiver covers exactly one diff
The owner SHALL be able to waive the need for a change by signing a reason together with a fingerprint of the diff. A waiver SHALL count only when the diff itself adds it, its signature is valid and its fingerprint matches.

#### Scenario: Small fix with a waiver
- **WHEN** a diff holds a fix and a signed waiver for that fix
- **THEN** the check passes

#### Scenario: Diff changes after signing
- **WHEN** a file is edited after the waiver was signed
- **THEN** the check fails

#### Scenario: Old waiver reused
- **WHEN** the only matching waiver already exists on the base
- **THEN** the check fails

### Requirement: Signing needs the owner
Approving and waiving SHALL require an interactive terminal and a passphrase-protected key that no SSH agent holds, whether the session's agent or 1Password's. They SHALL refuse when an agent that is set up cannot be asked. Approving SHALL refuse a change that fails strict validation.

#### Scenario: Called without a terminal
- **WHEN** `approve` runs with no terminal on standard input
- **THEN** it refuses and writes nothing

#### Scenario: Key without a passphrase
- **WHEN** the approval key has no passphrase
- **THEN** signing is refused

#### Scenario: Key loaded in the agent
- **WHEN** the SSH agent already holds the approval key
- **THEN** signing is refused

#### Scenario: Key held by 1Password's agent
- **WHEN** 1Password's SSH agent offers the approval key, although the session uses another agent
- **THEN** signing is refused

#### Scenario: Agent cannot be asked
- **WHEN** an agent socket exists but the agent does not answer
- **THEN** signing is refused with the reason

#### Scenario: No agent set up
- **WHEN** 1Password's agent socket does not exist and the session has no agent
- **THEN** the agent check does not refuse signing

#### Scenario: Invalid change
- **WHEN** `approve` names a change that fails `openspec validate --strict`
- **THEN** it refuses and writes nothing

### Requirement: Pull requests cannot weaken their own check
The pull request check SHALL take its workflow and the allowed keys from the base branch of the repository it judges, and its code from the commit that defines the workflow, and SHALL NOT run code from the pull request.

#### Scenario: Pull request adds its own key
- **WHEN** a pull request adds a key to `openspec/allowed_signers` and signs with it
- **THEN** the check fails

#### Scenario: Pull request rewrites the check
- **WHEN** a pull request changes the checking code so that it always passes
- **THEN** the pull request is still judged by the code on the base branch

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

### Requirement: A plan names its issue
A change SHALL be signed, and SHALL cover a diff, only when its `proposal.md` holds a line `Issue: #<number>` or `Issue: <owner>/<repo>#<number>`. Whether that issue exists is not checked.

#### Scenario: Proposal names its issue
- **WHEN** a diff archives a signed change whose proposal holds `Issue: #12`
- **THEN** the change can cover the diff

#### Scenario: Signed change without an issue
- **WHEN** a diff archives a signed change whose proposal names no issue
- **THEN** the change does not cover the diff

#### Scenario: Approving without an issue
- **WHEN** `approve` names a change whose proposal names no issue
- **THEN** it refuses, says why and writes nothing

### Requirement: Another repository can run the check
A repository without the gate's code SHALL be able to run the pull request check by calling the gate's workflow in dotfiles at a full commit hash. The check SHALL fail when the workflow cannot tell which commit it comes from.

#### Scenario: Called from a public repository
- **WHEN** a public repository calls the workflow and a pull request changes its code without a signed change or waiver
- **THEN** the check fails and names the file

#### Scenario: Called from a private repository
- **WHEN** a private repository calls the workflow and a pull request changes only its `README.md`
- **THEN** the head is fetched and the check passes

#### Scenario: Commit of the workflow unknown
- **WHEN** the run cannot say which repository and commit the workflow comes from
- **THEN** the check fails before it judges anything

#### Scenario: Required check in dotfiles
- **WHEN** a pull request of dotfiles is checked
- **THEN** the result is reported as `spec-gate`
