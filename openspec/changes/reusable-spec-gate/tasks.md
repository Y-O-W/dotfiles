# Tasks

## 1. Workflow

- [x] 1.1 Change `test/spec_gate_workflow_test.rb` to fail first: both triggers; the gate checked out from `job.workflow_repository` at `job.workflow_sha` into `gate/`; the base into `judged/`; a first step that fails when either is empty; the job still named `spec-gate`
- [x] 1.2 Add failing tests: the fetch gets the token through the environment, neither checkout keeps a credential, and the command is `gate/bin/spec-gate check --repo judged`
- [x] 1.3 Change `.github/workflows/spec-gate.yml` until they pass

## 2. Trial

- [ ] 2.1 Ask the owner before creating the throwaway repositories
- [ ] 2.2 Run the direct path on a copy of dotfiles: documentation passes, a code change fails
- [ ] 2.3 Call it from a public and a private repository with the same two pull requests, and record the Actions policy the public one needed
- [ ] 2.4 Ask the owner to delete the throwaway repositories

## 3. Documentation

- [ ] 3.1 Document in `README.md` the caller file, the check to require, the Actions policy as tried, and that the pin is a commit of `main`

## 4. Finish

- [ ] 4.1 Workflow follow-up: tick, correct and comment the issue and epic with the pull request, and check the epic's open sub-issues
- [ ] 4.2 End with `bundle exec rake`
