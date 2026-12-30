# Tasks

## 1. Runtimes and tools are pinned in CI

- [x] 1.1 Write failing tests in `test/tool_versions_test.rb`: the pins of Ruby, Python, Node, `uv`
  and `shellcheck` are exact versions, and a line such as `26` is rejected by name. Verify they fail.
- [x] 1.2 Write failing tests for the comparison: a tool of another version fails and names the tool,
  the pin and the version found; outside CI nothing is compared. Verify they fail.
- [x] 1.3 Add `lib/tool_versions.rb` for 1.1 and 1.2, and verify the comparison tests pass.
- [x] 1.4 In `ci.yml`, name the versions in a job-level `env` block, add `actions/setup-python@v7`,
  give `setup-node` and `setup-uv` the exact versions, and install `shellcheck` from its release with
  a checksum in place of the `brew` step. Verify `test/tool_versions_test.rb` passes.
- [x] 1.5 Update the README's version policy: the rows of Python, Node, `uv` and `shellcheck`, that
  runtimes are exact, and the PostgreSQL exception with its reason. Verify each row matches `ci.yml`.

## 2. Script dependencies are locked

- [x] 2.1 Write failing tests: every tracked Python script with dependencies has a lockfile beside
  it, and two lockfiles record the same versions of a shared library. Verify they fail.
- [x] 2.2 Run the scoring test with `--locked` and the audit test with the script's locked
  interpreter, and have `test/ci_workflow_test.rb` count lockfiles as declaring dependencies. Verify
  these fail for the missing lockfiles and cache pattern.
- [x] 2.3 Lock both scripts with `uv lock --script` on 0.14.0. Verify the audit and scoring tests
  pass, the recorded findings are unchanged and the lockfiles name only `pypi.org`.
- [x] 2.4 In `cache-dependency-glob`, add the lockfiles and drop the audit tests, which no longer
  pass dependencies. Verify `test/ci_workflow_test.rb` passes.
- [x] 2.5 Edit a script's dependencies without locking again, verify the tests fail and leave the
  lockfile unchanged, then revert the edit.
- [x] 2.6 Name the lockfiles in the README's lockfile table and verify the paths exist.

## 3. `uv` on the Mac comes from the Brewfile

- [x] 3.1 Add a failing test to `test/brewfile_test.rb` that the Brewfile lists `brew "uv"`.
- [x] 3.2 Add `brew "uv"` to `home/dot_Brewfile` and verify the test passes.
- [x] 3.3 Install the formula, then remove only `~/.local/bin/uv` and `~/.local/bin/uvx`. Verify
  `which -a uv` shows only Homebrew's, and `vibe --version` still runs.
- [x] 3.4 Remove the README's paragraph about the standalone `uv` and verify no text still names it.

## 4. Check

- [x] 4.1 Run `bundle exec rake` and verify it passes.
- [x] 4.2 On the pull request, verify both CI runs pass and their logs show the pinned versions.

## Workflow follow-up

- Tick, correct and comment the issue and epic with the pull request: add Node to the criteria of
  #158, and in #84 record that Node is exact and that PostgreSQL stays on its lines.
- Check the open sub-issues of #84 (#87, #88, #89) against what was built.
- Archive the change in the same pull request.
