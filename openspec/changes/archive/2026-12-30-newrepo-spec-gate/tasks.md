# Tasks

## 1. Instructions

- [x] 1.1 Add failing tests to `test/newrepo_test.rb` for the purpose: refused when missing, empty, over 350 characters or two lines, with nothing created; `&`, `/`, `\` and `$HOME` arrive in `AGENTS.md` as given
- [x] 1.2 Add failing tests for `templates/newrepo/agents.md`: no placeholder, `spec-gate check`, every guarded folder of the gate, the signing rule, and the steps before a merge
- [x] 1.3 Add the template as written in `design.md`, and make `newrepo` write the title, purpose and template; verify 1.1 and 1.2 pass

## 2. First commit

- [x] 2.1 Extend the test stubs of `openspec`, `curl` and `gh`, and add failing tests: workflow and preset name one hash, the allowed keys are the fetched ones, a failed or hashless link removes the folder, an OpenSpec without presets creates nothing
- [x] 2.2 Add `templates/newrepo/spec-gate.yml` and the steps to `newrepo`; verify 2.1 and the existing secret tests pass
- [x] 2.3 Add a failing test that the caller file in `README.md` equals the template, then make them match

## 3. GitHub settings

- [x] 3.1 Add failing tests on what the `gh` stub receives: public gets the description, the policy and the ruleset; private gets neither and says nothing blocks a merge; a refused policy or ruleset still tries the other and exits with an error
- [x] 3.2 Add `actions-policy.json` and `ruleset.json` under `templates/newrepo/` and the steps to `newrepo`; verify 3.1 passes

## 4. Trial on GitHub

- [x] 4.1 Ask the owner before creating a throwaway public repository
- [x] 4.2 Create it with the branch's `newrepo` and read back the policy and the ruleset; verify a `README.md` pull request passes `spec-gate / spec-gate` and a code pull request fails it
- [x] 4.3 Ask the owner to delete the repository and verify it is gone

## 5. Documentation

- [x] 5.1 Update the `newrepo` text in `README.md` and its `--help`; verify every option and requirement is named
- [x] 5.2 In the vault, replace the two new-repo recipes in `workflow_git.md` with a pointer to `newrepo`, keeping the steps for an existing folder until #132, and point `template_agents_md.md` to the file in dotfiles; verify with `make check`

## 6. Finish

- [x] 6.1 End with `bundle exec rake`

## Workflow follow-up

- Archive the change, then tick, correct and comment the issue and epic with the pull request.
- Revise the open sub-issues of #126 that the build affects (#132 at least).
