# Proposal

Epic: #126
Issue: #137

## Why

A signed change is meant to be used once, but the gate infers that from what the base's archive holds, and change folders are exempt. Editing or deleting an archived change needs no approval, and afterwards its signed folder can be added again beside any code. This was reproduced in throwaway repos on 2026-12-23.

## What Changes

- **BREAKING**: a change name is used once. A change whose name is already archived on the base covers nothing, and `approve` refuses it.
- **BREAKING**: adding, editing or deleting a file in an archive folder that is on the base needs approval, and so does changing or deleting a waiver that is on the base. New change folders and newly archived changes stay exempt.
- A waiver's fingerprint includes the waivers the diff changes or deletes, not only the other files.
- The README says that `spec-gate` is to be required only together with up-to-date branches, because a passing check is not run again when `main` moves.
- The first change's design records that the admin bypass is kept.

Not in this change: changing the ruleset, which the owner does.

## Capabilities

### New Capabilities
None.

### Modified Capabilities
- `spec-gate`: what a finished approval covers, and which files are exempt.

## Impact

- Changed: `lib/spec_gate.rb`, `lib/spec_gate/approval.rb`, `lib/spec_gate/signer.rb`, their tests, `README.md`
- Changed: the archived `design.md` of `add-spec-gate` (one note; its signature has been used)
- The pull request is judged by the gate as it is on `main`, so it is the first real run of `spec-gate`.
