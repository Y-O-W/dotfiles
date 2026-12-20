# Design

## Context

The five scripts keep their language. Tests are Minitest tests that run them as subprocesses in the
`Sandbox` from `test/sandbox.rb`. `literal_run_eval.py` and `empty___init__.py` are chezmoi source
names for `run_eval.py` and `__init__.py`, so a test of the eval copies them under those names.

## Goals / Non-Goals

**Goals:** meet the new requirements with small edits, each covered by a test.

**Non-Goals:**
- The cleanups and the `viewer.html` finding in issue #104.
- Two evaluations of the same skill running in one project at the same time.
- How ids are shown in `score.md` and `score.csv`: examples stay space-separated, so ids with
  spaces are hard to tell apart there, and a `|` in an id still breaks the table.

## Decisions

**One command file per evaluation run.** `run_eval` creates it, passes its name to the workers and
removes it in a `finally`. Alternative: keep one file per worker and match the name prefix, rejected
because every query would still see up to ten identical skills, and a run testing another
description of the same skill would be counted too.

**Read `product_ids.txt` with `csv.reader`.** That is the format `to_csv` writes, so existing audit
folders score correctly without a new audit. Alternative: change the writer to raw lines, rejected
because it changes two files and breaks reading of ids that are already quoted.

**`lsof -ti tcp:PORT -sTCP:LISTEN`.** It still stops an unrelated program that listens on the port.
Alternative: never kill and always fall back to a free port, rejected because restarting the viewer
on the same address is the reason the code exists.

**`--diff-filter=ACMR`, and `AR` for the policy check.** A rename without edits is checked too.

**Capture, then filter.** `update-dev-versions` runs `rbenv install -l` once into a variable and
lets the `grep` filters fail without ending the script. The same applies to `brew search`. Each
empty result gets its own message, and no "newer line" or "new major" note.

**Test tools.** `claude`, `rbenv`, `brew`, `gem` and `chezmoi` are stubs. The score test runs
`score_audit.py` through `uv run`, as the skill does, with `UV_CACHE_DIR` pointing at the real
cache because the sandbox `HOME` is empty. CI installs `uv` with `astral-sh/setup-uv`. The port
test uses real `lsof` and two child processes.

## Risks / Trade-offs

- [The score test downloads pandas on a cold cache] → Only the first run needs the network.
- [`lsof` may be missing on the CI runner] → The test fails in CI, not silently; install it there.
- [A rename of an old script that breaks a rule is now blocked] → Intended. Skip once with
  `git commit --no-verify`.

## Migration Plan

`bin/` commands run from the repository. The hook and the skills take effect after `chezmoi apply`.
Rollback is a revert.
