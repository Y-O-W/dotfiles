# Tasks

## 1. Default model

- [x] 1.1 Add a test in `test/claude_settings_test.rb` that reads the tracked base and expects model `claude-sonnet-5-6` with effort `high`; verify it fails
- [x] 1.2 Set both in `home/.chezmoitemplates/claude-settings.json`; verify the test passes
- [x] 1.3 Say in the README's Claude Code section where the default model is set; verify the text names the file
- [x] 1.4 Apply with `chezmoi apply ~/.claude/settings.json`; verify the live file holds both values and keeps `autoMode`
- [x] 1.5 End with `bundle exec rake`
