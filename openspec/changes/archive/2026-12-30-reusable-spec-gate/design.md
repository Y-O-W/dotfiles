# Design

## Context

`spec-gate.yml` runs on `pull_request_target`, checks out the base of the judged repository,
fetches the pull request head and runs `bin/spec-gate check` from that checkout. The ruleset of
dotfiles requires a check named `spec-gate`.

## Goals / Non-Goals

**Goals:** one copy of the gate, usable by public and private repositories, with no weaker
guarantee than dotfiles has today.

**Non-Goals:** writing the caller file in new repositories (#130); rolling it out (#132); pull
requests that raise the pinned commit (#131).

## Decisions

### One workflow file, two triggers

`on:` gets `workflow_call` next to `pull_request_target`. dotfiles keeps running it directly, so
its required check keeps the name `spec-gate`.

- *Alternative: a second file that dotfiles calls too.* A called job is reported as
  `<caller job> / <job>`, so the required check `spec-gate` would never report after the merge and
  every pull request would be blocked.
- *Alternative: a second file that only others use.* Two copies of the steps.

### Two checkouts

The gate's code goes to `gate/`, from `job.workflow_repository` at `job.workflow_sha`. The judged
repository goes to `judged/`, at the base of the pull request. The command is
`gate/bin/spec-gate check --repo judged`.

In a called workflow the `github` context is the caller's, so it cannot name the gate's commit;
the `job.workflow_*` contexts do. A first step fails when either is empty, because an empty
`repository` would check out the judged repository instead.

### A token for the one fetch

The head is fetched after a checkout with `persist-credentials: false`, so no token is stored. A
public repository needs none, but a private one does, and the fetch would fail there today. The
step passes `github.token` to that one `git fetch` as a header. The permissions stay
`contents: read`, and no code of the pull request runs.

### The caller

A repository adds this file, which needs approval there like any other:

```yaml
name: Spec gate
on:
  pull_request_target:
    branches: [main]
permissions:
  contents: read
jobs:
  spec-gate:
    uses: Y-O-W/dotfiles/.github/workflows/spec-gate.yml@<full commit hash>
```

The check to require there is `spec-gate / spec-gate`. The allowed keys are that repository's own
`openspec/allowed_signers`.

### Tried before the merge

Both paths are tried on throwaway repositories, pinned to the commit of this branch: a copy of
dotfiles (the direct run), and a public and a private repository that call it. Documentation
alone must pass and a code change must fail, which needs no keys. The owner agrees before any
repository is created, and sets their Actions policy.

## Risks / Trade-offs

- **Not documented: whether the default block on `pull_request_target` and its policy treat a
  calling file like a direct one.** → The trial on a public repository answers it; if it cannot be
  made to run, the change stops.
- **If `job.workflow_*` were empty in a direct run, dotfiles could merge nothing.** → The trial
  copy of dotfiles answers it before the merge. The admin bypass is the way back.
- **Every calling repository depends on dotfiles.** → If dotfiles turns private or the commit
  disappears, the check never passes, which fails closed. Pin a commit of `main`, not of a branch.
- **Each raise of the pin needs a signature or waiver in that repository.** → Accepted until
  #131.
