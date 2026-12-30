# Proposal: Other repositories can run the spec gate

Epic: #126
Issue: #150

## Why

The gate runs only in dotfiles: its workflow runs `bin/spec-gate` from the judged repository's own
base branch, and no other repository has that file. Until it can be shared, `newrepo` (#130) and
the rollouts (#132) cannot give a repository the check.

## What Changes

- `.github/workflows/spec-gate.yml` can also be called by another repository at a commit hash.
- The code that judges is checked out from the commit of the workflow itself, the judged
  repository next to it, as data.
- The pull request head is fetched with the run's read-only token, so a private repository works.
- `README.md` says how a repository calls the gate: the caller file, the name of the check to
  require and the Actions policy.
- dotfiles' own check keeps its name, `spec-gate`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `spec-gate`: the check's code comes from the commit that defines the workflow, and another
  repository can run it.

## Impact

`.github/workflows/spec-gate.yml`, `test/spec_gate_workflow_test.rb` and `README.md`. The Ruby
code does not change: `spec-gate check` already takes `--repo`. A repository that calls the gate
depends on dotfiles staying public and on the pinned commit staying reachable.
