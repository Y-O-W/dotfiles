# Design

## Context

`bin/newrepo` is a bash script of about 220 lines. It takes `AGENTS.md` from a code block in a
vault note, commits once, pushes, and gives a public repository a ruleset with no required check.
`spec-gate` is already on `PATH` from dotfiles and judges whatever repository it is run in, so a
new repository needs no copy of the gate. Tried on 2026-12-30 in a scratch project:
`openspec preset add spec-gate https://github.com/Y-O-W/dotfiles` writes the head of `main` as
`sha:` into `openspec/config.yaml`.

## Goals / Non-Goals

**Goals:** a new repository is under the gate from its first pull request, with nothing left to
fill in.

**Non-Goals:** existing folders and repositories (#132); raising a pin (#131); Claude and git
hooks (#129).

## Decisions

### `newrepo` stays in bash

It runs only on the owner's machine, and its test already drives it with stubbed tools. The
stubs can record what is sent to GitHub.

- *Alternative: rewrite in Ruby.* It would rewrite the secret check and the cleanup for no new
  behaviour.

### Fixed text lives in `templates/newrepo/`

`agents.md`, `spec-gate.yml`, `ruleset.json` and `actions-policy.json`. #130 asked for the
template next to `bin/newrepo`; a folder beside `bin/` is used because `bin/` is on `PATH` and
holds commands. `NEWREPO_AGENTS_TEMPLATE` still overrides the instructions.

- *Alternative: heredocs in the script.* Markdown, YAML and JSON are then neither readable as
  such nor checkable by a test.

### The script writes the title and purpose, the template is only the body

`AGENTS.md` is `# <name>`, the purpose and then the template file, so nothing is substituted
into the template.

- *Alternative: replace a placeholder with `sed` or `${var//…}`.* `&`, `/` and `\` in the
  purpose change the result, and bash versions differ in how they quote the replacement.

### One commit of dotfiles for all three

`openspec preset add` picks the head of `main`. The script reads that hash from
`openspec/config.yaml`, writes it into the workflow file and fetches
`openspec/allowed_signers` at it from `raw.githubusercontent.com`.

- *Alternative: copy the files of the local checkout.* It may be on a branch or edited.
- *Alternative: build the signers line from `~/.ssh/spec_approval.pub`.* The signer does not
  trust that file, since anything could have rewritten it.

### GitHub settings: policy, then ruleset, both attempted

A missing policy with a required check blocks every pull request, which is the safe side. A
missing ruleset leaves `main` open, so a failure of one does not skip the other. The ruleset
requires `spec-gate / spec-gate` from GitHub Actions (integration 15368) with an up-to-date
branch, and the admin role may bypass it, as in dotfiles.

### The template

Body of `templates/newrepo/agents.md`, after the title and purpose:

```markdown
## Commands

- Approval: `spec-gate check` lists the committed files that still need it.

## Code

- The change that adds the first code adds here the commands that set up and check the repository.
- Ask before adding a dependency or deleting a file.
- Never commit `.env`, `*.key` or `settings.local.json`.

## Changes

- Spec first: any code or config change needs an OpenSpec change, whether or not behaviour
  changes. Free without one: `LICENSE`, the files of a new change, and a `README.md` that is not
  under a hidden folder, `skills/`, `home/` or `openspec/`.
- Every change has an epic and an issue on GitHub, the issue a sub-issue of the epic; create the
  issue first if there is none. `proposal.md` names them with the lines `Epic: #<number>` and
  `Issue: #<number>`, and the gate refuses a plan that names no issue.
- Never sign. `spec-gate approve <change>` and `spec-gate waive "<reason>"` are the owner's to
  run: propose the change, ask, and implement after it is signed. Don't handle the approval key
  or its passphrase, and don't write `openspec/allowed_signers`, `approval.sig` or
  `openspec/waivers/`.
- One change, one pull request: implement it and archive it there.
- Work on a branch. Never push to `main`, and never merge past a failing check.

## Before offering a pull request for merge

A change is not finished when it is verified, synced and archived.

- Tick what it met on the issue, correct the issue and epic where the build differs, and comment
  on both with the pull request.
- Add `Closes #<number>` to the pull request when every criterion left on the issue is met.
- Check the open sub-issues of its epic against what was built and revise those the build
  affects, without asking. The comment on the epic lists each one touched, or says that none was
  affected.
```

### Tried on GitHub before the merge

Stubs cannot show that GitHub accepts the policy: its API is documented, but only reading it has
been tried. One throwaway public repository is made with the branch's `newrepo`, after the owner
agrees. A pull request with only a `README.md` change must pass and one with code must fail. The
owner deletes the repository.

## Risks / Trade-offs

- **An agent with the owner's `gh` login can use the admin bypass.** → Accepted, as in dotfiles:
  it is the way back from a lost key.
- **A private repository's check blocks nothing.** → GitHub Free; the output says so.
- **Every new repository depends on dotfiles staying public.** → Already so for any caller; the
  check fails closed.
- **A newer OpenSpec may write the preset link differently.** → The script stops if it finds no
  40-character hash.
