# Design

## Context

See proposal.md for the motivation. Constraints that shape the approach:

- The agent runs as the owner: it can write any file and use any unlocked key, but cannot type a passphrase.
- The SSH config adds keys to the agent and keychain for every host, so the GitHub key cannot serve as proof.
- The owner plans to use 1Password's SSH agent. It offers only keys stored as SSH Key items, and by default one approval covers the whole application for 8 hours ([1Password docs](https://developer.1password.com/docs/ssh/agent/security), read 2026-12-23). It is usually set through `IdentityAgent`, which `ssh-add` does not read.
- The repo is public, so a required status check is available. Private repos on GitHub Free cannot block a merge.
- A later step runs this check in other repos, some without a Gemfile.

## Goals / Non-Goals

**Goals:**
- One implementation that CI, a Claude Code hook and a git hook can all call.
- A pass or fail that depends only on two commits, never on the agent's judgment.

**Non-Goals:**
- Judging whether the code does what the signed plan says. Review covers that.
- Stopping an agent that attacks the gate on purpose, for example by tampering with the local `approve` command.
- Per-repo exempt lists (#130) and reproducible version bumps (#131).

## Decisions

**Ruby standard library, `git` and `ssh-keygen` only.** `bin/spec-gate` stays thin over `lib/spec_gate.rb`. No gems, so another repo can run it without a bundle. Shell was rejected: the logic has data structures and needs unit tests.

**Read the diff with `git diff --raw --no-renames` from the merge base.** It gives modes and blob ids in one call. Without rename detection, moving `lib/x.rb` to `x.md` shows as a delete that still needs approval.

**SSH signatures (`ssh-keygen -Y sign -n spec-gate`), allowed keys in `openspec/allowed_signers`.** Already installed everywhere, and the file format takes several approvers later. GPG adds a dependency. A GitHub review approval cannot be told apart from one made with the agent's `gh` login.

**Sign a fingerprint, not the files.** For a plan: the change name without its archive date, then a SHA-256 per file in the folder, with checked task boxes read as unchecked. The signature is `approval.sig` in the folder, so it moves with an archive. A test showed an extra file passes `openspec validate --strict` and survives `openspec archive`.

**A change covers only the diff that archives it.** Counting any diff that touches the folder was rejected: a signed change waiting on `main` would approve unrelated code for as long as someone ticked a task. The cost is that one change is one pull request, so large work is split into several changes.

**Waivers are files the diff adds: `openspec/waivers/<id>` and `<id>.sig`.** The fingerprint lists each changed path with its base and head blob ids, leaving out the waiver folder. Unrelated commits on `main` keep it valid. A change to a touched file does not.

**The pull request workflow uses `pull_request_target`.** It runs the workflow as it is on `main`, checks out `main`, fetches the pull request head as data and runs `main`'s code against it. Permissions are read-only and no credential is persisted. Plain `pull_request` was rejected: a pull request could edit the workflow and skip the check. The usual danger of `pull_request_target`, running untrusted code, does not arise because no file from the head is executed.

**Signing guards are checked, not assumed.** A terminal on standard input, a passphrase (`ssh-keygen -y -P ""` must fail) and a public key absent from every agent. The key is `~/.ssh/spec_approval`, overridable with `SPEC_GATE_KEY`.

**Two agent sockets are asked with `ssh-add -L`:** `SSH_AUTH_SOCK` and 1Password's `~/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock`. A missing socket means no agent. A socket that does not answer (exit 2) refuses. Reading `IdentityAgent` from `ssh -G` was rejected, because the answer depends on the host asked about. The socket list is a library argument for tests, not an environment variable, so the command cannot be told to skip an agent.

**The approval key never becomes a 1Password SSH Key item.** Its passphrase may be kept in 1Password as an ordinary item. The README says so.

**The exempt rule names what is safe.** Only `LICENSE`, `README.md`, change folders and waivers pass. A list of agent instruction files was rejected: the names change with the tools, and a missing name would pass unsigned. The cost is that other documentation needs a waiver or a change. It is one method, the single place #130 makes configurable.

## Risks / Trade-offs

- A valid signature lets any code through in the same diff, related to the plan or not → pull request review.
- A signed change waiting on `main` can still be spent once on unrelated code, by archiving it → pull request review.
- An archive can write more into a main spec than the delta says → pull request review.
- The `protect-main` ruleset has an admin bypass, which also works for an agent using the owner's login → decide whether to keep it when making the check required. Decided 2026-12-23: kept, as the way back from a lost key.
- Whether a locked 1Password still lists its keys is untested, and an agent set up elsewhere than the two sockets is not seen. The guard catches a setup mistake, it does not prove the key is unreachable → the key stays out of 1Password.
- A socket left behind by a quit 1Password refuses signing until the app runs again → the message says so.
- A lost approval key blocks every change → the owner adds a new key in a pull request and merges it with the admin bypass.
- More friction for small fixes → the waiver is one command.

## Migration Plan

1. The owner creates the key and adds its public half to `openspec/allowed_signers` in this change's pull request.
2. The workflow only starts to run once it is on `main`, so this pull request is approved by review, not by the gate.
3. After merging, a test pull request without a change confirms the check fails. Then the owner may mark it required.

Rollback: remove the required status, then revert the pull request.

## Open Questions

- Whether the check should also require a test for each scenario.
- How several approvers work in team repos (#130 and the private rollout).
