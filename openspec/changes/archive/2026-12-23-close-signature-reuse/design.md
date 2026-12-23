# Design

## Context

See proposal.md for the motivation. The gate keeps no record of its own: whether an approval was used is read from the base commit, so whatever can change the archive without approval can reset it.

A second gap is about time. The workflow checks the pull request against the base as it was when the run started, and a re-run uses the same commit. `protect-main` does not require branches to be up to date, so two pull requests carrying the same signed change can both pass, and the second stays green after the first merges. Git merges the identical folders without a conflict. Reproduced locally on 2026-12-23.

## Goals / Non-Goals

**Goals:**
- One signature, one use, still decided from two commits only.

**Non-Goals:**
- Stopping someone who holds the owner's login. The admin bypass allows that.
- Catching a signed change that was never used and is restored later. Like one waiting on `main`, it is left to review.

## Decisions

**A name is spent, not a content.** A change covers nothing when the base already archives a change of that name. The signature binds the name, so copying under another name breaks it. This replaces the content comparison, which an edit of the archive defeats. Searching the base's whole history for the signature was rejected: it is slower, depends on the clone's depth and still needs the next rule. The cost is that a name is never reused.

**Finished archive folders and waivers on the base are not exempt.** Without this, deleting an archive would free its name. `unapproved` lists the base's archive folders once, so that a file added to one is caught as well as an edit or a deletion.

**The waiver fingerprint leaves out only added waiver files.** Today it leaves out the whole waiver folder, so every diff that only deletes waivers would have the same fingerprint. No waiver exists yet, so nothing has to be signed again.

**The stale pass is closed by a ruleset setting, not by code.** With "require branches to be up to date", updating the second branch starts a new run against the new base, and the name rule refuses it. A second workflow on pushes to `main` was rejected: it would only report after the merge. The owner turns the setting on when making `spec-gate` required; the README says to.

**The admin bypass is kept** (owner, 2026-12-23). It is the way back from a lost key. It also lets anything using the owner's login merge past a failing check, the agent included.

## Risks / Trade-offs

- A short change name may collide with an old one → `approve` refuses before the passphrase is asked for.
- Fixing a typo in an archived change now needs a waiver → accepted.
- Until the ruleset is changed, the stale pass remains → the owner step is in the tasks' follow-up.

## Migration Plan

The pull request is judged by the gate on `main`, which still uses the old rules. The new rules apply from the next pull request. Rollback: revert the pull request.
