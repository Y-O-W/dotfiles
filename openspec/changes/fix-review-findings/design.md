# Design

## Context

All three scripts exist and have no tests. Per the project rules they keep their language (Python,
bash, sh), and the new tests are Minitest tests that run them as subprocesses.

## Goals / Non-Goals

**Goals:** fix the three behaviours in the specs with small edits, each covered by a test.

**Non-Goals:**
- Moving logic to `lib/`.
- The other bugs in issue #104.
- Escaping in `viewer.html` itself. It builds some HTML from benchmark data and spreadsheets with
  `innerHTML`, which this change does not review or touch.

## Decisions

**Escape every `<` in the embedded JSON as `\u003c`.** `<` only occurs inside JSON strings, so the
replacement is safe and the decoded values are identical. Replacing only `</` would miss
`<!--<script`, which also changes where the browser ends a script block.

**NUL-separated git output.** `newrepo` is bash, so it reads `git diff --cached --name-only -z`
with `read -r -d ''`. `lint-shell` is POSIX sh, so it pipes the same output through `tr '\0' '\n'`,
for both the file list and the added-file list, and passes `--literal-pathspecs` where a name is
used as a pathspec. Alternative: `core.quotePath=false`, rejected because names with quotes,
backslashes or control characters stay quoted.

**Commit by path.** `git commit -m <message> -- "${changed[@]}"` commits only those paths and
leaves the rest of the index alone. Alternative: refuse to run when anything is staged, rejected
because it blocks a safe update.

**Testing without touching the machine.** Each test works in a temporary directory with its own
`HOME` and git config. `rbenv`, `brew`, `gem`, `chezmoi`, `gh` and `openspec` are stubs on `PATH`.
`update-dev-versions` is copied into a temporary repository, because it finds the repository from
its own location. `shellcheck`, `python3` and `git` are real; CI's Ubuntu runner has them.

## Risks / Trade-offs

- [A version file with the user's own uncommitted edits is committed with the bump, as today] →
  Unchanged behaviour; the commit is local and printed for review before pushing.
- [Paths containing a newline are still not linted] → Already a documented limit of the hook.
- [macOS has bash 3.2, CI has bash 5] → Run `bundle exec rake` locally before committing.

## Migration Plan

`bin/` commands run from the repository. The hook and the viewer take effect after
`chezmoi apply`. Rollback is a revert.
