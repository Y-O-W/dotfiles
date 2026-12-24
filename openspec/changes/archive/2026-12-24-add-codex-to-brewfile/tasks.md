# Tasks

## 1. Brewfile

- [x] 1.1 Add `test/brewfile_test.rb` asserting the `codex` cask and the `openai.chatgpt`
  extension; with the uncommitted Brewfile edit stashed, verify the test fails
- [x] 1.2 Restore the Brewfile edit (from `brew bundle dump`) and verify the test passes and
  `bin/sync-dotfiles` reports no drift

## 2. Documentation and checks

- [x] 2.1 Add `openai.chatgpt` to the extension table in the README's "Editor" section and verify
  the table names it
- [x] 2.2 Run `bundle exec rake` and verify it passes

## Workflow follow-up

- Archive the change in the same pull request.
- Before offering the pull request for merge, tick, correct and comment the issue and epic with it.
- After merging, run `chezmoi apply`.
