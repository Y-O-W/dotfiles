# dotfiles

macOS dev environment managed with chezmoi. `README.md` explains the layout.

## Code

- Write new code in Ruby. Shell (bash, sh, zsh) is fine for what runs on the machine itself.
- Another language only if Ruby can't do the job: list the file and the reason in
  `test/exceptions.txt`, and ask before adding it. Existing Python keeps its language.
- Spec first: propose an OpenSpec change before adding or changing behaviour.
- Test first: write a failing Minitest test, then the code that passes it.
- Logic goes in `lib/<path>.rb` with its test in `test/<path>_test.rb`; `bin/` commands stay thin.
- `bundle exec rake` must pass before a commit. It validates the specs and runs the tests.
- Never add a file to `test/grandfathered.txt` to get a test to pass.
