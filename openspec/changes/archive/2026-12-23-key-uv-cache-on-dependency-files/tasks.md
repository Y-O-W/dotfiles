# Tasks

## 1. The cache key follows the declared dependencies

- [x] 1.1 Write failing tests in `test/ci_workflow_test.rb` for the two test-suite scenarios in the spec; on the current `ci.yml` they fail and name the three declaring files
- [x] 1.2 Set `cache-dependency-glob` in `.github/workflows/ci.yml`; the tests pass
- [x] 1.3 Run `bundle exec rake` and see it pass

## Workflow follow-up

- On the pull request's CI run, check that the warning is gone on both runners and the cache key no longer ends in `no-dependency-glob`.
- Archive the change in this pull request.
- Comment on #139 and #84 with the pull request; it closes #139.
