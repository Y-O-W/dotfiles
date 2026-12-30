# Proposal: AGENTS.md matches the evidence on agent context files

Epic: #126
Issue: #148

## Why

`AGENTS.md` grew as rules were added, and was never checked against what helps an agent. Published
studies now show that a context file adds cost, that agents follow a stale line over the code, and
that only what an agent cannot work out is worth its place. Read against the gate, one line of ours
is already wrong: not every `README.md` is free to change.

## What Changes

- Add the commands to set up, check and list what needs approval.
- Say that `home/` is the chezmoi source, and that a deployed file is changed there.
- Correct which files are free to change without a plan.
- Forbid pushing to `main` and merging past a failing check.
- Say to implement only after the plan is signed, the order `README.md` already gives.
- Group the rules under headings, in the order the work happens. No rule is removed.
- Add tests that hold these lines to the gate's code.

## Capabilities

### New Capabilities

- `agent-instructions`: what the repository's agent instructions must tell an agent, and that it
  stays true to the code.

### Modified Capabilities

None. The rules of `change-tracking` stay as they are, only placed differently.

## Impact

`AGENTS.md` and a new `test/agent_instructions_test.rb`. `CLAUDE.md` stays the one-line import.
The `AGENTS.md` template for new repos is not changed here; it belongs to #130.
