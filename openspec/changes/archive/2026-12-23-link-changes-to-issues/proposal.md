# Proposal

Epic: #126
Issue: #138

## Why

A change counts as finished once it is verified, synced and archived, while its epic and issue on GitHub keep their old state. After the spec gate was merged, #127 and #126 still had unticked and outdated criteria.

## What Changes

- Every proposal names its epic and its issue.
- **BREAKING**: `spec-gate` refuses to sign, or to count, a change whose proposal names no issue.
- `AGENTS.md` and `openspec/config.yaml` require that each implemented change updates its issue and epic and comments on both, before its pull request is offered for merge.
- The `change-to-github-epic` skill covers a new change under an existing epic, and the update after implementation.

Not in this change: the gate does not check that the issue exists or was commented. Other repos get the rules through #130 and #132.

## Capabilities

### New Capabilities
- `change-tracking`: how an OpenSpec change stays in step with its GitHub epic and issue.

### Modified Capabilities
- `spec-gate`: a covering plan must name its issue.

## Impact

- Changed: `lib/spec_gate/approval.rb`, `lib/spec_gate/signer.rb`, their tests, `AGENTS.md`, `openspec/config.yaml`, `README.md`, `home/private_dot_claude/skills/change-to-github-epic/SKILL.md`
- Comes after `close-signature-reuse` (#137), which changes the same code.
- The skill is deployed to `$HOME`, so it takes effect in every repo after `chezmoi apply`.
