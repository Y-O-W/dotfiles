# Design

## Context

The ruleset `protect-main` (id 26270217) is a repository setting with no copy in this repo. It
requires `test (ubuntu-latest)`, `test (macos-latest)` and `spec-gate`, on an up-to-date branch,
with an admin bypass.

## Goals / Non-Goals

**Goals:**
- A missing macOS runner no longer blocks a merge.

**Non-Goals:**
- Shortening the wait, or changing the workflow.

## Decisions

- **Remove only the required context.** Read the ruleset, drop `test (macos-latest)` and write it
  back, so the other rules and the bypass stay as they are.
- **Apply it before merging this change's pull request**, so that pull request is not held by the
  run the change is about. It is applied only after the plan is signed.
- **Not `macos-26-intel`.** It keeps a required macOS run, but on an architecture the Mac this
  repo sets up does not have.
- **Not `continue-on-error`.** A job that never gets a runner runs no step.
- **Not removing the job.** It is the only run on bash 3.2 and BSD tools.

## Risks / Trade-offs

- [A macOS-only break reaches `main`] → the run on the push to `main` shows it. Read the macOS
  result before merging when it is there, and fix a failed test.
- [Cancelled macOS runs become something to ignore] → `gh run rerun <run-id> --failed` gets the
  result for a change that touches shell scripts.

## Migration Plan

Rollback: add `{"context": "test (macos-latest)", "integration_id": 15368}` back to the ruleset's
required checks, and archive a change that restores the requirement.
