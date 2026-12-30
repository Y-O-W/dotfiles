# dotfiles

macOS dev environment managed with chezmoi. `README.md` explains the layout.
`home/` is the chezmoi source: change a deployed file there, never its copy in `$HOME`.

## Commands

- Setup: `bundle install`
- Check: `bundle exec rake` validates the specs and runs the tests. It must pass before a commit.
- Approval: `bin/spec-gate check` lists the committed files that still need it.

## Code

- Write new code in Ruby. Shell (bash, sh, zsh) is fine for what runs on the machine itself.
- Another language only if Ruby can't do the job: list the file and the reason in
  `test/exceptions.txt`, and ask before adding it. Existing Python keeps its language.
- Test first: write a failing Minitest test, then the code that passes it.
- Logic goes in `lib/<path>.rb` with its test in `test/<path>_test.rb`; `bin/` commands stay thin.
- Never add a file to `test/grandfathered.txt` to get a test to pass.

## Changes

- Spec first: any code or config change needs an OpenSpec change, whether or not behaviour
  changes. Free without one: `LICENSE`, the files of a new change, and a `README.md` that is not
  under a hidden folder, `skills/`, `home/` or `openspec/`.
- Every change has an epic and an issue on GitHub, the issue a sub-issue of the epic; create the
  issue first if there is none. `proposal.md` names them with the lines `Epic: #<number>` and
  `Issue: #<number>`, and the gate refuses a plan that names no issue.
- Never sign. `bin/spec-gate approve <change>` and `bin/spec-gate waive "<reason>"` are the
  owner's to run: propose the change, ask, and implement after it is signed. Don't handle the
  approval key or its passphrase, and don't write `openspec/allowed_signers`, `approval.sig` or
  `openspec/waivers/`.
- One change, one pull request: implement it and archive it there. The gate counts a signed
  change only in the diff that archives it, so split large work into several changes.
- Work on a branch. Never push to `main`, and never merge past a failing check.

## Before offering a pull request for merge

A change is not finished when it is verified, synced and archived.

- Before offering its pull request for merge, tick what it met on the issue, correct the issue and
  epic where the build differs, and comment on both with the pull request.
- Add `Closes #<number>` to the pull request when every criterion left on the issue is met.
- Check the open sub-issues of its epic against what was built and revise those the build affects,
  without asking. The comment on the epic lists each one touched, or says that none was affected.

## Gotchas

- Check plugins, tools and skills before aborting a task that seems out of reach.
- Ask for guidance and approval when inconsistencies arise.
