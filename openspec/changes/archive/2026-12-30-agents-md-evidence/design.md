# Design

## Context

`AGENTS.md` is about 40 lines and is loaded into every session through `CLAUDE.md`. Codex reads it
directly. `test/change_tracking_test.rb` checks some of its phrases.

The review found the file close to what the evidence supports. The edits are corrections and
additions, not a rewrite.

## Goals / Non-Goals

**Goals:** state what an agent cannot infer, keep every line true, keep it short.

**Non-Goals:** the template for new repos (#130); new hooks or checks on `main`; a rule in the
user-level `CLAUDE.md`.

## Evidence

None of the studies is strong evidence: all are preprints or vendor documentation, and none studied
a repository like this one.

| Source | Finding | What it changes | Read |
| --- | --- | --- | --- |
| [Gloaguen et al.](https://arxiv.org/abs/2602.11988) | Context files did not generally improve success and raised cost by over 20%. Their instructions were followed; repository overviews did not help | Add no overview or layout section; add only what is not obvious | in part |
| [Lulla et al.](https://arxiv.org/abs/2601.20404) | Median runtime 28.64% lower with the file; correctness not measured | Keep the file | full |
| [McMillan](https://arxiv.org/abs/2605.10039) | No detectable effect of length (25 to 500 lines), position, splitting or a conflicting file. Compliance fell as a session went on (found after the fact) | Headings are for the reader, not for compliance. Keep the end-of-work reminders that `openspec/config.yaml` repeats | abstract and conclusion |
| [Xu and Wu](https://arxiv.org/abs/2610.30571) | 90.1% of choices followed a stale instruction file rather than the code | Correct the exempt line, and test it against the gate | full |
| [Tsuchida et al.](https://arxiv.org/abs/2611.04367) | A rule worded with a condition was followed less often (one rule tested) | Word new rules as direct instructions | full, on 2026-12-23 |
| [Claude Code docs](https://code.claude.com/docs/en/memory) | Aim under 200 lines; be specific; a rule that cannot bend belongs in a hook or deny rule | Stay short; add commands | in part |

## Decisions

- **Hold the text to the code with tests.** A stale line is the clearest risk found, so the folder
  names come from `SpecGate::GUARDED_FOLDERS` rather than being repeated in the test.
- **State the protection of `main` although a ruleset enforces it.** The admin bypass lets anything
  using the owner's login merge past a check, and Codex has no deny rule for it.
- **"Implement after it is signed"** is new in `AGENTS.md`. `README.md` already lists approval
  before the test and the code. Strike it if the agent may implement while waiting.
- **Keep `CLAUDE.md`.** Claude Code reads `AGENTS.md` by itself since 2.1.277 when there is no
  `CLAUDE.md`, but the import stays the documented way to share one file.

## Proposed text

```markdown
# dotfiles

macOS dev environment managed with chezmoi. `README.md` explains the layout.
`home/` is the chezmoi source: change a deployed file there, never its copy in `$HOME`.

## Commands

- Setup: `bundle install`
- Check: `bundle exec rake` validates the specs and runs the tests. It must pass before a commit.
- Approval: `bin/spec-gate check` lists the committed files that still need it.

## Code

- Write new code in Ruby. Shell (bash, sh, zsh) is fine for what runs on the machine itself.
- Another language only if Ruby can't do the job: list the file and the reason in
  `test/exceptions.txt`, and ask before adding it. Existing Python keeps its language.
- Test first: write a failing Minitest test, then the code that passes it.
- Logic goes in `lib/<path>.rb` with its test in `test/<path>_test.rb`; `bin/` commands stay thin.
- Never add a file to `test/grandfathered.txt` to get a test to pass.

## Changes

- Spec first: any code or config change needs an OpenSpec change, whether or not behaviour
  changes. Free without one: `LICENSE`, the files of a new change, and a `README.md` that is not
  under a hidden folder, `skills/`, `home/` or `openspec/`.
- Every change has an epic and an issue on GitHub, the issue a sub-issue of the epic; create the
  issue first if there is none. `proposal.md` names them with the lines `Epic: #<number>` and
  `Issue: #<number>`, and the gate refuses a plan that names no issue.
- Never sign. `bin/spec-gate approve <change>` and `bin/spec-gate waive "<reason>"` are the
  owner's to run: propose the change, ask, and implement after it is signed. Don't handle the
  approval key or its passphrase, and don't write `openspec/allowed_signers`, `approval.sig` or
  `openspec/waivers/`.
- One change, one pull request: implement it and archive it there. The gate counts a signed
  change only in the diff that archives it, so split large work into several changes.
- Work on a branch. Never push to `main`, and never merge past a failing check.

## Before offering a pull request for merge

A change is not finished when it is verified, synced and archived.

- Before offering its pull request for merge, tick what it met on the issue, correct the issue and
  epic where the build differs, and comment on both with the pull request.
- Add `Closes #<number>` to the pull request when every criterion left on the issue is met.
- Check the open sub-issues of its epic against what was built and revise those the build affects,
  without asking. The comment on the epic lists each one touched, or says that none was affected.

## Gotchas

- Check plugins, tools and skills before aborting a task that seems out of reach.
- Ask for guidance and approval when inconsistencies arise.
```

## Risks / Trade-offs

- A longer file costs tokens in every session → about ten lines are added.
- The tests check phrases, not meaning → they catch a removed or outdated statement, not a
  misleading one.
