# Design

## Context

See proposal.md for the motivation. The gate decides from two commits and calls no service. The agent writes the GitHub updates with the owner's `gh` login. `openspec update` rewrites the skills under `.agents/`, so rules added there would be lost.

## Goals / Non-Goals

**Goals:**
- A change cannot be approved without an issue to update.
- The update and comment are part of the instructions every step of a change is given.

**Non-Goals:**
- Proving that the comment was made (owner, 2026-12-23).

## Decisions

**The link is a line in `proposal.md`.** It is what the owner reads before signing, and the signature covers it. Metadata in `.openspec.yaml` was rejected as less visible.

**The gate checks the line, the rules cover the rest.** A CI job reading the issue's comments was rejected by the owner: a comment does not start a new run, so each pull request would need a re-run by hand.

**Rules live in `AGENTS.md` and `openspec/config.yaml`.** In the config, `rules.proposal` asks for both lines, `rules.tasks` for the follow-up bullet, and `operations.apply.guidance` and `operations.archive.guidance` for the update and comment. The generated OpenSpec skills are not edited.

**The `change-to-github-epic` skill carries it to other repos.** It is installed for every project. Today it stops once the issues are created.

**Waivers need no issue.** They are for small fixes the owner signs directly.

## Risks / Trade-offs

- The agent can skip the comment → it is visible in the pull request review, where the owner looks first.
- A made-up issue number passes → the owner reads the line before signing.
- Changes signed before this lands but not yet archived would need the line, and so a new signature → `close-signature-reuse` already names its issue.

## Migration Plan

Merge after `close-signature-reuse`. Rollback: revert the pull request.
