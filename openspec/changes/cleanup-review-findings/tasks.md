# Tasks

## 1. Eval review page

- [x] 1.1 Add `test/viewer_escaping_test.rb`: render grades and benchmark in `node` with the values from the spec in every data field. Verify it fails
- [x] 1.2 Escape quotes in `escapeHtml` and apply it to every data value in `viewer.html`; verify the test passes
- [x] 1.3 Add `test/viewer_spreadsheet_test.rb`: render a spreadsheet with rich text markup and script links through the page's `renderXlsx` and the pinned SheetJS. Verify it fails
- [x] 1.4 Read without cell HTML and drop cell links in `renderXlsx`; verify the test passes and a normal spreadsheet still shows its rows and merged cells

## 2. Settings template

- [x] 2.1 Add `test/claude_settings_test.rb`: `chezmoi cat` on a temporary source whose base holds template text; also assert a live `autoMode` block is kept. Verify the first case fails
- [x] 2.2 Add a step that installs chezmoi v2.75.0 to `.github/workflows/ci.yml` and verify the test runs in CI
- [x] 2.3 Use `include` in `modify_settings.json`; verify the test passes and `chezmoi cat ~/.claude/settings.json` matches its output from before

## 3. Shell setup

- [x] 3.1 Remove the pyenv and nvm blocks from `dot_zshrc` and `dot_zprofile`; verify `zsh -n` passes on both and no `pyenv` or `nvm` remains
- [x] 3.2 Check the README for mentions of pyenv or nvm and verify none is stale

## 4. JSON compare and merge

- [x] 4.1 Add `test/json_drift_test.rb` for equality, merge order, the dropped `autoMode` and a byte-identical rewrite of the tracked base. Verify it fails
- [x] 4.2 Add `lib/json_drift.rb` and verify the test passes
- [x] 4.3 Replace both Python programs in `bin/sync-dotfiles`; verify `shellcheck` passes and the report on this machine matches the one from before

## 5. Feed audit

- [x] 5.1 Add `test/feed_audit_test.rb`: audit a fixture that produces every rule code and record the findings and notes. Verify it passes before any change, fails with one rule broken on purpose, and passes again with the rule restored
- [x] 5.2 Cache column access and split `audit()` by check area; verify the test still passes unchanged

## 6. File embedding

- [x] 6.1 Add `test/embed_file_test.rb` covering each file type and a read error. Verify it passes before any change, fails with one file type's result broken on purpose, and passes again once restored
- [x] 6.2 Deduplicate `embed_file` and verify the test still passes unchanged

## 7. Integration

- [x] 7.1 End with `bundle exec rake` and verify it passes

## Workflow follow-up

- After the merge: tick the seven items in issue #104 and run `chezmoi apply`.
