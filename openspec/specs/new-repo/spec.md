# new-repo Specification

## Purpose

Sets what a repository made with `newrepo` holds in its first commit and how it is protected on
GitHub, so that it is under the spec gate from the start.

## Requirements

### Requirement: The first commit puts the repository under the gate
The first commit SHALL hold the workflow that calls the gate of dotfiles, the link to the preset `spec-gate` and the `openspec/allowed_signers` of dotfiles, all three taken at the same commit of the `main` of dotfiles.

#### Scenario: Repository created
- **WHEN** `newrepo` creates a repository
- **THEN** the workflow and the preset link name the same full commit hash, and the allowed keys are those of dotfiles at that commit

#### Scenario: dotfiles cannot be reached
- **WHEN** the preset or the allowed keys cannot be fetched
- **THEN** `newrepo` fails, creates no commit and removes the half-built folder

### Requirement: The purpose is given when the repository is created
`newrepo` SHALL require `--purpose` with one line of at most 350 characters, and SHALL write it unchanged under the name in `AGENTS.md`. With a GitHub repository it SHALL also use it as the description.

#### Scenario: No usable purpose
- **WHEN** the purpose is missing, empty, longer than 350 characters or has more than one line
- **THEN** `newrepo` fails before creating anything

#### Scenario: Purpose with characters special to a shell
- **WHEN** the purpose holds `&`, `/`, a backslash or `$HOME`
- **THEN** `AGENTS.md` holds it exactly as given

### Requirement: The instructions of a new repository are complete
The `AGENTS.md` of a new repository SHALL hold no placeholder, SHALL require a change for every code or config change, and SHALL name as free every folder rule that the gate applies.

#### Scenario: Instructions read
- **WHEN** `AGENTS.md` of a new repository is read
- **THEN** it holds no placeholder, and it names `spec-gate check` and every folder in which the gate does not exempt a `README.md`

### Requirement: The instructions carry the change and issue rules
The `AGENTS.md` of a new repository SHALL require an epic and an issue for every change, SHALL forbid the agent to sign, and SHALL ask it to update the issue and epic and revise the open sub-issues before offering a pull request for merge.

#### Scenario: A change is finished
- **WHEN** an agent reads what to do before offering a pull request for merge
- **THEN** it is told to update and comment on the issue and epic and to revise the open sub-issues

### Requirement: A public repository requires the check
For a public repository `newrepo` SHALL allow the gate's workflow, and only it, to run on `pull_request_target`, and SHALL protect `main`: pull request, no force push, no deletion, and the check `spec-gate / spec-gate` on an up-to-date branch. A repository admin SHALL be able to bypass this.

#### Scenario: Public repository created
- **WHEN** `newrepo` creates a public repository
- **THEN** the Actions policy and the ruleset are set as described

#### Scenario: A setting cannot be made
- **WHEN** GitHub refuses the Actions policy or the ruleset
- **THEN** `newrepo` still tries the other, keeps the repository and exits with an error naming what is not set

### Requirement: A private repository gets the files only
For a private repository `newrepo` SHALL set no Actions policy and no ruleset, SHALL keep the local guard for `main` and SHALL say that the check cannot be required.

#### Scenario: Private repository created
- **WHEN** `newrepo` creates a private repository
- **THEN** it sends GitHub no policy and no ruleset, and its output says that nothing blocks a merge on a failed check

### Requirement: Missing tools stop it before anything is created
`newrepo` SHALL check what it needs, including an OpenSpec that can link presets, before it creates the folder.

#### Scenario: OpenSpec too old
- **WHEN** the installed OpenSpec cannot link presets
- **THEN** `newrepo` fails with that reason and creates nothing
