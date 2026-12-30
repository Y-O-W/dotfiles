# Proposal: Every repository can link one shared OpenSpec preset

Epic: #126
Issue: #152

## Why

The rules for epics, issues and follow-up live only in the `openspec/config.yaml` of dotfiles, so
no other repository gets them. `newrepo` (#130) and the rollouts (#132) need one place to link.

## What Changes

- `presets/spec-gate.yaml` holds the shared rules and the apply and archive guidance.
- The preset asks for a failing test first where a change has behaviour to test.
- `openspec/config.yaml` links the preset by local path and keeps only what is particular to
  dotfiles.
- The tests of the shared rules ask OpenSpec for the combined instructions instead of reading
  `config.yaml`.
- `README.md` says how another repository links the preset.

## Capabilities

### New Capabilities

- `shared-preset`: one set of OpenSpec rules that dotfiles and other repositories use.

### Modified Capabilities

None. `change-tracking` keeps its requirements; only the file that states the rules changes.

## Impact

`presets/spec-gate.yaml` (new), `openspec/config.yaml`, `test/change_tracking_test.rb`,
`test/shared_preset_test.rb` (new) and `README.md`. Presets need OpenSpec 2.4.0 or later.
New changes of dotfiles record `preset: spec-gate` in place of `schema`.
