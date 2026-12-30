# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Pull requests cannot weaken their own check
The pull request check SHALL take its workflow and the allowed keys from the base branch of the repository it judges, and its code from the commit that defines the workflow, and SHALL NOT run code from the pull request.

#### Scenario: Pull request adds its own key
- **WHEN** a pull request adds a key to `openspec/allowed_signers` and signs with it
- **THEN** the check fails

#### Scenario: Pull request rewrites the check
- **WHEN** a pull request changes the checking code so that it always passes
- **THEN** the pull request is still judged by the code on the base branch
