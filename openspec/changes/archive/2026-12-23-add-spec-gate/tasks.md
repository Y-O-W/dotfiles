# Tasks

## 1. Exempt files and the failing default

- [x] 1.1 In `test/spec_gate_test.rb`, write failing tests for the exempt scenarios (documentation, agent instructions, lockfile, symlink, executable, rename, proposal only) and for an unreadable base, each against a temporary git repo; `bundle exec rake test` shows them failing
- [x] 1.2 Read the diff between merge base and head in `lib/spec_gate.rb`, failing closed on any git error; the unreadable base test passes
- [x] 1.3 Write `SpecGate.exempt?` in `lib/spec_gate.rb`, naming what is exempt rather than what steers an agent; the exempt tests from 1.1 pass
- [x] 1.4 Add `bin/spec-gate check` with exit 0 (pass), 1 (fail) and 2 (usage or error), naming each file that needs approval; a test runs the command and checks all three

## 2. Signed plans

- [x] 2.1 Write failing tests, with throwaway keys, for every scenario under "A signed plan covers a diff" and "Main specs change only through an archive"; they fail
- [x] 2.2 Fingerprint a change folder and verify `approval.sig` against the base's `openspec/allowed_signers`; the signed plan tests pass
- [x] 2.3 Require a newly archived signed change with a matching delta for each edited main spec; the main spec tests pass

## 3. Waivers

- [x] 3.1 Write failing tests for every scenario under "A signed waiver covers exactly one diff"; they fail
- [x] 3.2 Fingerprint a diff and verify waiver files added by it; the waiver tests pass
- [x] 3.3 Add a test that `openspec validate --all --strict` still passes with a file in `openspec/waivers/`; it passes

## 4. Signing commands

- [x] 4.1 Write failing tests for every scenario under "Signing needs the owner", the agent ones against throwaway `ssh-agent` sockets passed to the library; they fail
- [x] 4.2 Add `bin/spec-gate approve <change>` and `waive "<reason>"` with the terminal, passphrase and agent guards (both sockets in design.md) and the strict validation; the tests pass
- [x] 4.3 Document key creation, `approve`, `waive` and that the key must not become a 1Password SSH Key item in the README; the documented commands match `bin/spec-gate --help`

## 5. Pull request check and rules

- [x] 5.1 Write failing tests that a head which adds its own key, or rewrites the checking code, is still judged by the base; they fail
- [x] 5.2 Make `check` read the allowed keys from the base commit and run against a given repo path; the tests pass
- [x] 5.3 Add `.github/workflows/spec-gate.yml` (`pull_request_target`, base checkout, head fetched as data, read-only permissions, no persisted credentials) and a test asserting those settings
- [x] 5.4 Replace the "Spec first" rule in `AGENTS.md` and README "Code in this repo" with the by-path rule, including that the agent never signs; both name the two commands
- [x] 5.5 The owner creates `~/.ssh/spec_approval` with a passphrase and `openspec/allowed_signers` holds its public half; `ssh-keygen -y -P "" -f ~/.ssh/spec_approval` fails
- [x] 5.6 Run `bundle exec rake` and see it pass

## 6. One pull request per change

- [x] 6.1 Write failing tests that a signed change covers a diff only when the diff archives it, including a waiting change with a ticked task; they fail
- [x] 6.2 Count only newly archived changes, state the rule in `AGENTS.md` and the README; `bundle exec rake` passes
- [x] 6.3 Accept `.sig` files in `lib/conventions.rb`; a test covers it, and it passes with a signed change in the tree

## Workflow follow-up

- This first change is approved by review of its pull request; the workflow only runs once it is on `main`.
- After merging, open a pull request without a change and confirm the check fails.
- The owner decides whether to require the check in the ruleset and whether to keep the admin bypass.
- Archive the change in this pull request.
