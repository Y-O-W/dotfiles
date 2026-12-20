# Proposal

## Why

The code review in issue #104 found five more bugs (3 to 7). Each makes a tool give a wrong result,
stop something it shouldn't, or skip a check without saying so.

## What Changes

- Trigger evals offer each query one copy of the skill under test, however many run in parallel.
- Feed scoring reads product ids as `feed_audit.py` wrote them, including spaces, commas and quotes.
- Starting the eval viewer stops only the process listening on its port.
- `lint-shell` checks renamed scripts, and applies the naming and shebang rules to their new names.
- `update-dev-versions` says when a version lookup finds nothing and carries on.

## Capabilities

### New Capabilities

- `skill-trigger-evals`: how a skill description is tested for triggering.
- `feed-audit-scoring`: how audit findings are matched to Merchant Center reports.
- `eval-review-server`: how the eval review page is served.

### Modified Capabilities

- `staged-file-checks`: the shell lint also covers renamed scripts.
- `dev-version-updates`: a lookup that finds nothing no longer ends the run.

## Impact

- `skill-creator-plus`: `scripts/literal_run_eval.py`, `eval-viewer/generate_review.py`
- `shopping-feed-audit`: `scripts/score_audit.py`
- `home/dot_git-hooks/executable_lint-shell`, `bin/update-dev-versions`
- Tests under `test/`. They also need `uv` and `lsof`; CI gets a step that installs `uv`.
- A renamed script with a name or shebang that breaks the rules now blocks the commit.
