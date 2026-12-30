# Design

## Context

OpenSpec 2.4.0 added presets: a folder with `presets/<name>.yaml`, linked in `config.yaml` by
`repo` and commit or by `path`. A preset's context, rules, guidance and lifecycle actions come
before the project's own, which can add to them but not remove them. A change records the preset
it was created with, and only such a change gets it. Tried on 2.4.2: a project can link a preset
from its own root with `path: ..`.

## Goals / Non-Goals

**Goals:** each shared rule stated once, used by dotfiles itself and linkable elsewhere.

**Non-Goals:** writing the link and the `AGENTS.md` template in new repositories (#130); rolling
out (#132); raising a repository's pin (#131); lifecycle actions, as dotfiles has none.

## Decisions

### `presets/spec-gate.yaml` at the repository root

OpenSpec looks for `presets/` at the top of a linked repository. The preset is named like the
command, the workflow and the spec it belongs with. Linking it does not switch the gate on:
the workflow and the required check do. The name is recorded in every change, so it is not
changed later.

- *Alternative: `spec-gated`.* It matches nothing else.

### dotfiles links its own preset by path

```yaml
presets:
  - path: ..
    use: [spec-gate]
```

- *Alternative: link by commit, as others do.* A rule edit would not apply to dotfiles until a
  second change raised the hash.

### What moves and what stays

| In the preset | Stays in `config.yaml` |
|---|---|
| The epic and issue lines of a proposal | `context` |
| Failing test first where there is behaviour | Tests are Minitest |
| End with the project's own check | The check is `bundle exec rake` |
| The workflow follow-up task | |
| All apply and archive guidance | |

### Tests ask OpenSpec

A test puts `presets/` and `openspec/config.yaml` into a temporary project, creates a change and
reads the instructions. That covers what an agent is given, and fails if OpenSpec refuses the
preset.

- *Alternative: merge the two YAML files in the test.* It would test our idea of the merge.

### Tried from GitHub before the merge

In a temporary folder, a project links `spec-gate` from the pushed branch commit, which needs no new
repository.

## Risks / Trade-offs

- **The rules are advice.** → Only the gate enforces; it checks the signature and the issue line.
- **A change created with `--schema` gets no shared rules.** → `openspec new change` takes the
  linked preset by default.
- **This change records `schema`, being older than the link,** so after the move it gets only the
  rules of dotfiles. → `AGENTS.md` states the follow-up.
- **A repository on OpenSpec older than 2.4.0 has no presets,** and what it does with the link is
  untested. → The rollout (#132) checks the version.
