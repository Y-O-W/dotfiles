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
