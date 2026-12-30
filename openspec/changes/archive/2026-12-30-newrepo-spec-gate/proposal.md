# Proposal

Epic: #126
Issue: #130

## Why

`bin/newrepo` creates repositories without the spec gate, the shared rules or the CI check, and
its `AGENTS.md` template still lets the agent decide which changes need a spec. The gate (#150)
and the preset (#152) can now be used from another repository, and under them the first commit is
the only one that needs no signature, so a new repository has to be complete from the start.

## What Changes

- The `AGENTS.md` template moves from the vault into dotfiles. It requires a change for any code
  or config change, carries the change and issue rules, and has no `Commands` or `Layout`
  placeholders.
- **BREAKING:** `newrepo` requires `--purpose "<one line>"`. It goes into `AGENTS.md` and, with a
  GitHub repository, into its description.
- The first commit also holds the shared preset, the file that calls the gate and the owner's
  `openspec/allowed_signers`, all taken at one commit of the `main` of dotfiles.
- A public repository also gets the Actions policy that lets the gate run, and a ruleset that
  requires the check `spec-gate / spec-gate` on an up-to-date branch, with the admin bypass.
- A private repository gets the files only: GitHub Free cannot require its check.
- The new-repo recipe in the Git workflow note is replaced by a pointer to `newrepo`.

## Capabilities

### New Capabilities

- `new-repo`: what a repository created by `newrepo` holds and how it is protected.

### Modified Capabilities

None. The secret check of `staged-file-checks` stays as it is.

## Impact

- `bin/newrepo`, `test/newrepo_test.rb`, new files under `templates/newrepo/`, `README.md`.
- `newrepo` needs OpenSpec 2.4.0 or later, `curl` and a network, also with `--local-only`.
- Outside the repository: `workflow_git.md` and `template_agents_md.md` in the vault.
- Existing repositories are untouched; rolling out to them is #132.
