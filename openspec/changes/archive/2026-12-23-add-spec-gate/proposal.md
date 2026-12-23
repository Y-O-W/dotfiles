# Proposal

## Why

The rule "spec first" is only text in `AGENTS.md`, and the agent decides which changes it applies to. Nothing checks it, and OpenSpec has no gate of its own. This is the first step of the epic Y-O-W/dotfiles#126, piloted in this repo (Y-O-W/dotfiles#127).

## What Changes

- A check, `bin/spec-gate check`, judges the diff between a base and a head commit. It passes when only exempt files changed, when the diff archives a change whose plan the owner signed, or when the owner signed a waiver for exactly that diff. Everything else fails.
- The owner signs with `bin/spec-gate approve <change>` or `bin/spec-gate waive "<reason>"`, using a passphrase-protected key that is used for nothing else.
- A pull request workflow runs the check, taking the workflow, the code and the allowed keys from `main`.
- **BREAKING** for contributors: every code or config change in this repo needs an OpenSpec change or a waiver, not only a change of behaviour.
- `AGENTS.md` and the README state the rules.

Not in this change: Claude Code and git hooks (#129), rollout to other repos and `newrepo` (#130), and passing reproducible version bumps (#131).

## Capabilities

### New Capabilities
- `spec-gate`: which changes may reach `main` without, or with, the owner's signed approval.

### Modified Capabilities
None.

## Impact

- New: `bin/spec-gate`, `lib/spec_gate.rb`, `test/spec_gate_test.rb`, `.github/workflows/spec-gate.yml`, `openspec/allowed_signers`
- Changed: `AGENTS.md`, `README.md`, `lib/conventions.rb` (accepts signature files)
- Needs `git` and `ssh-keygen`; Ruby standard library only
- One manual step for the owner: create the approval key. Requiring the check in the GitHub ruleset is a second, optional one.
- Until #131, a version bump that regenerates OpenSpec files needs a waiver.
