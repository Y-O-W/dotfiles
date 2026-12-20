# Design

## Context

Tests are Minitest tests that run the scripts in the `Sandbox` from `test/sandbox.rb`.
`viewer.html` is a single page with inline script. Its `escapeHtml` uses a DOM element, which
escapes `<`, `>` and `&` but not quotes, and it is also used inside a `title="…"` attribute.

## Goals / Non-Goals

**Goals:** meet the new requirements, and make the three refactors without changing output.

**Non-Goals:**
- Replacing SheetJS, or keeping rich formatting and safe links in the spreadsheet preview.
- Rewriting the shell parts of `sync-dotfiles`, `newrepo` or `update-dev-versions`.

## Decisions

**Escape in `viewer.html`, including quotes.** `escapeHtml` replaces `& < > " '` itself and is
applied to every data value in the grading and benchmark HTML, numbers included. Alternative: build
those tables with DOM calls, rejected as a rewrite of about 200 lines.

**Test the page's functions in `node`.** The test takes `escapeHtml`, `renderGrades` and
`renderBenchmark` out of the page and runs them against a minimal stand-in for `document`. The
JavaScript stays inside the Ruby test. Alternative: a headless browser, rejected as a new
dependency.

**Spreadsheets: `cellHTML: false`, and drop cell links.** With SheetJS 0.20.3, the version the page
loads, rich text reaches `sheet_to_html` as unescaped HTML, and `javascript:` and `data:` links are
kept. With both measures a hostile file rendered as text only. Alternative: sanitise the produced
HTML, rejected as more code to get right. The test runs the real library, because the flaw is in
what it produces: it downloads the pinned file once into the temporary directory and checks the
page's integrity hash before using it.

**`include` for the base.** `include ".chezmoitemplates/claude-settings.json"` reads the file
without evaluating it. The test runs real `chezmoi cat` on a temporary source directory; CI
installs the version used locally, v2.75.0.

**`lib/json_drift.rb`.** It has two operations, "equal as data" and "merge the live file into the
base". `sync-dotfiles` calls it with `ruby`. If `ruby` can't run it, the file counts as real drift,
as it does today without `python3`. The merge must write the tracked base byte for byte as before:
two-space indent, unescaped Unicode, trailing newline.

**Refactors are pinned by tests written first.** For `audit()` and `embed_file`, a test records the
current output and must still match after the change. It passes before the change, which differs
from the failing-first rule, since behaviour must not change. To show each of these tests can
catch a change, the code is broken on purpose once, the test must fail, and the code is restored.
`audit()` becomes one function per check area with a shared `add`, and column access is cached.

**Delete the pyenv and nvm blocks.** Neither is installed, and `node` comes from Homebrew.

## Risks / Trade-offs

- [The audit fixture misses a rule and the split breaks it] → The test asserts that the fixture
  produces every rule code in `audit()`.
- [A cached column is changed in place by one check and seen by the next] → Checks only derive new
  series; the recorded output would show it.
- [A SheetJS upgrade changes what is escaped] → The test reads the version and hash from the page,
  so it runs against whatever the page loads.
- [Ruby and Python compare `1` and `true` differently] → Ruby treats them as different, so such a
  file shows as drift, which errs on the side of showing more.

- [The spreadsheet test needs the network on a cold cache] → Only the first run downloads.

## Migration Plan

The shell files, the viewer, the settings template and the skill take effect after `chezmoi apply`.
Rollback is a revert.
