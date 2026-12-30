# Design: CI tools are pinned and script dependencies locked

## Context

What CI runs today (run of 2026-12-30):

| Tool | Source | Version |
|---|---|---|
| Ruby | `.ruby-version`, a link to `home/dot_ruby-version` | exact, 4.0.10 |
| Node | `setup-node`, line `26` | 26.15.1 |
| Python | the runner image | not recorded |
| `uv` | `setup-uv`, no version | 0.14.0 (latest) |
| `shellcheck` | Ubuntu image; `brew install` on macOS | not recorded on Ubuntu; 0.12.0 |

Two facts shape the approach:

- `test/sandbox.rb` runs commands with `unsetenv_others: true`. Only `PATH`, `HOME` and the git
  variables reach a sandboxed test, so a setting passed in another variable, `UV_PYTHON` for one,
  is dropped there.
- `uv run` rewrites a lockfile that no longer matches the script, without failing. With `--locked`
  it fails instead. Tried on 0.11.26 and 0.14.0.

## Goals / Non-Goals

**Goals:** one place in `ci.yml` to raise a CI pin; a failure that names the tool when a pin is not
what runs.

**Non-Goals:** OpenSpec's version (#87), how pins get raised (#88), checking the Mac against the pins
(#89), the runner images and the system `bash`, which `shell-script-testing` takes from the image on
purpose.

## Decisions

### Pins live in a job-level `env` block of `ci.yml`

Python, Node, `uv` and `shellcheck` are named there, and the steps read `${{ env.* }}`. Ruby stays in
`.ruby-version`. A root `.python-version` or `.node-version` was rejected: tools on the Mac read
those too, and a pin applies only where the shared result is produced, so the Mac floats.

Versions: Python 3.14.11, Node 26.15.1, `uv` 0.14.0, `shellcheck` 0.12.0.

### Python comes from `actions/setup-python`

It puts the interpreter first on `PATH`, which reaches both the `python3` tests and `uv run` inside
the sandbox. `setup-uv`'s `python-version` input was rejected: it sets `UV_PYTHON`, which the sandbox
drops, so `ci.yml` would look pinned while those tests ignored it.

### `shellcheck` is a release download checked against a checksum

Both runners fetch the named release into `$RUNNER_TEMP/bin`, ahead of any preinstalled copy, and
verify its SHA-256, taken from the release's asset digests. This replaces
`command -v shellcheck || brew install shellcheck`, which keeps whatever is there. Homebrew was
rejected because it installs only the current version; a third-party action, because it adds a
dependency for a few lines.

### A test compares the running versions with the pins

The logic is in `lib/`, the test in Minitest. The check of the pins' form runs everywhere; the
comparison with the installed tools runs only when `CI` is set. A separate step in the workflow was
rejected: its logic would sit in YAML, untested. #89 still owns a check for installed versions in
general.

### One lockfile per script, made with `uv lock --script`

The scripts are run by path and declare their dependencies inline, so `uv` uses a lockfile beside
the script and would ignore a `pyproject.toml` in the skill folder. A test compares the two locks.

### The tests run the locked versions

The scoring test adds `--locked` to `uv run`. The audit test imports the script's functions from a
driver, so it can't run the script itself: it calls `uv sync --script <script> --locked`, asks
`uv python find --script <script>` for that environment's interpreter and runs the driver with it.
Exporting the lock to a requirements file was rejected: it adds a temporary file and tests a second
environment, not the script's own.

### The skill's instructions stay as they are

A plain `uv run` already uses the lockfile. `SKILL.md` also allows `python3` with pandas and openpyxl
where `uv` is missing; that path is unlocked and stays, for places that have no `uv`.

### The Mac's standalone `uv` is replaced by hand

Install the formula, then remove only `~/.local/bin/uv` and `~/.local/bin/uvx`. uv's full uninstall
guide also clears its cache, Python and tool directories, which Homebrew's `uv` shares and where
`mistral-vibe` lives. `~/.local/bin` stays on `PATH`.

### PostgreSQL stays on its major lines

The one runtime that is not exact: `postgresql@15` and `postgresql@17` name a line, the Brewfile
can't name a patch release, and no required check or committed file depends on one. The README
records the exception.

## Risks / Trade-offs

- [Exact pins go stale, security patches included] → raised by hand until #88 picks a mechanism.
- [The locks hold other `pandas` versions for Python 3.10 than for 3.11 and later, and only 3.14 is
  tested] → accepted; CI runs one Python.
- [A local run can disagree with CI] → accepted by the version policy.
- [The Mac's `uv` jumps three minor releases] → CI already runs 0.14.0, and the tests run it locally.

## Migration Plan

`chezmoi apply` deploys the lockfiles and the Brewfile. To go back, revert the pull request; the
standalone `uv` can be reinstalled with its installer.
