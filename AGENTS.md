# dotfiles

macOS dev environment managed with chezmoi. `README.md` explains the layout.

## Code

- Write new code in Ruby. Shell (bash, sh, zsh) is fine for what runs on the machine itself.
- Another language only if Ruby can't do the job: list the file and the reason in
  `test/exceptions.txt`, and ask before adding it. Existing Python keeps its language.
- Spec first: any code or config change needs an OpenSpec change, whether or not behaviour
  changes. Only `LICENSE`, `README.md` and the files of a change are free to edit.
- One change, one pull request: implement it and archive it there. The gate counts a signed
  change only in the diff that archives it, so split large work into several changes.
- Never sign. `bin/spec-gate approve <change>` and `bin/spec-gate waive "<reason>"` are the
  owner's to run: propose the change, then ask. Don't handle the approval key or its passphrase,
  and don't write `openspec/allowed_signers`, `approval.sig` or `openspec/waivers/`.
- Test first: write a failing Minitest test, then the code that passes it.
- Logic goes in `lib/<path>.rb` with its test in `test/<path>_test.rb`; `bin/` commands stay thin.
- `bundle exec rake` must pass before a commit. It validates the specs and runs the tests.
- Never add a file to `test/grandfathered.txt` to get a test to pass.
