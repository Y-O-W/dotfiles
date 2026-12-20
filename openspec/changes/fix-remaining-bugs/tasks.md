# Tasks

## 1. Trigger evals

- [x] 1.1 Add `test/run_eval_test.rb`: run the eval with several workers and a stub `claude` that uses the first skill copy it finds; assert every query triggers and no copy is left. Verify it fails
- [x] 1.2 Create one command file per run in `literal_run_eval.py` and verify the test passes

## 2. Feed scoring

- [x] 2.1 Add `test/score_audit_test.rb`: score a fixture whose ids hold a space, a comma and a quote, written as `feed_audit.py` writes them, through `uv run`. Verify it fails
- [x] 2.2 Add the `astral-sh/setup-uv` step to `.github/workflows/ci.yml` and verify the test runs in CI
- [x] 2.3 Read `product_ids.txt` with `csv.reader` in `score_audit.py` and verify the test passes

## 3. Eval viewer port

- [x] 3.1 Add `test/review_port_test.rb`: start a listener and a connected client, call the port cleanup; assert the listener ends and the client runs on. Verify it fails
- [x] 3.2 Limit `lsof` to listening sockets in `generate_review.py` and verify the test passes

## 4. Renamed scripts

- [x] 4.1 Extend `test/lint_shell_test.rb` with both rename scenarios and verify the new cases fail
- [x] 4.2 Include renames in both file lists of `lint-shell`, update its header comment, and verify the tests and `shellcheck` pass

## 5. Empty version lookups

- [x] 5.1 Extend `test/update_dev_versions_test.rb` with both lookup scenarios and verify the new cases fail
- [x] 5.2 Handle empty lookups in `bin/update-dev-versions` and verify the tests and `shellcheck` pass

## 6. Integration

- [x] 6.1 End with `bundle exec rake` and verify it passes

## Workflow follow-up

- After the merge: tick bugs 3 to 7 in issue #104 and run `chezmoi apply`.
- At archive: widen the Purpose of `dev-version-updates` to cover how the run behaves, not only what it commits.
