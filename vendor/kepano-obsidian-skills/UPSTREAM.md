# kepano/obsidian-skills (vendored)

Third-party Agent Skills for Obsidian, vendored as **plain copies** so this repo alone can
restore them: no network, and no dependence on upstream still existing.

| | |
|---|---|
| Source | https://github.com/obsidianmd/obsidian-skills (Obsidian; Steph Ango). Formerly `kepano/obsidian-skills`, which still redirects |
| Pinned commit | `a53f5910cd68e7bad88ea52f2f4eb95b9aa40800` (2026-11-25, "Plugin: Add an Antigravity manifest"), the commit tagged `1.2.3` |
| Version | 1.2.3 (git tag `1.2.3`, also `plugins/obsidian/plugin.json` at that commit). Upstream has tags and releases since 1.1.0 (2026-11-11); the earlier pin was 1.0.1 at `3ccff53` |
| License | MIT, see `LICENSE` in this folder (upstream's, unchanged) |
| Verified | 2026-12-04: every skill below is byte-identical to upstream at the pinned commit (`diff -r` against the tarball). Upstream `main` was 4 commits ahead that day, touching only `README.md` and `plugins/obsidian/README.md` |
| Audit | 2026-12-04, the 194 lines added between 1.0.1 and 1.2.3: no scripts or non-Markdown files in any skill folder, no credentials, no fetches. One behaviour change: `defuddle` and `knap` now tell the agent to offer `npm install -g defuddle` and `npm install -g knap` (or `npx knap`, Node 20+) when the tool is missing. It is an offer, not an automatic install, but it adds a global npm dependency the first time it is accepted. **Accepted by the owner on 2026-12-04; the skills stay unmodified.** `obsidian-cli` now says to run `obsidian help` first and not to install the unrelated npm package `obsidian-cli` |
| Local modifications | none |

Upstream moved the skills from `skills/` to `plugins/obsidian/skills/` between 1.0.1 and 1.2.3, so a path filter on `skills/` finds nothing.

## What is vendored, and where it lives

Only each skill's own folder. They are tracked like any other skill in this repo and deployed by
`chezmoi apply` to `~/.claude/skills/<name>/`.

| Skill | Source in this repo |
|---|---|
| `defuddle` | `home/private_dot_claude/skills/defuddle/` |
| `json-canvas` | `home/private_dot_claude/skills/json-canvas/` |
| `knap` | `home/private_dot_claude/skills/knap/` |
| `obsidian-bases` | `home/private_dot_claude/skills/obsidian-bases/` |
| `obsidian-cli` | `home/private_dot_claude/skills/obsidian-cli/` |
| `obsidian-markdown` | `home/private_dot_claude/skills/obsidian-markdown/` |

Deliberately left out: upstream's `.claude-plugin/` (the marketplace manifest, only needed for the
interactive `/plugin marketplace add` flow; filesystem discovery needs just a `SKILL.md`). Upstream's
`README.md` and `LICENSE` are kept once, here, for provenance rather than duplicated per skill.

The copies on the Claude account (uploaded for Claude Desktop) and in Claude Code's `synced/` cache
are **derived** from these; they are never the source.

## Checking for a newer upstream

```sh
gh api repos/obsidianmd/obsidian-skills/compare/a53f5910cd68e7bad88ea52f2f4eb95b9aa40800...HEAD \
  --jq '"commits ahead: \(.ahead_by); skill files changed: \([.files[].filename | select(startswith("plugins/obsidian/skills/"))] | length)"'
```

## Updating the pin

1. Download upstream at the new commit and diff each skill against `home/private_dot_claude/skills/<name>/`:
   `gh api repos/obsidianmd/obsidian-skills/tarball/<sha> > up.tgz`, extract, `diff -r` against
   `plugins/obsidian/skills/<name>/`. The README to refresh is the repo root `README.md`.
2. Copy the changed skill files into `~/.claude/skills/<name>/`, then pull them into this repo with
   `bin/sync-dotfiles ~/.claude/skills/<name>` (a brand-new file needs `chezmoi add <file>`).
3. Update this file: commit SHA and date, version, the verified date, and any local modification.
   Refresh `LICENSE` and `README.md` if upstream changed them.
4. Review the diff and commit yourself.
5. Re-upload to Claude Desktop, one zip per skill: from `~/.claude/skills/skill-creator-plus/`,
   `python3 -m scripts.package_skill --all ~/.claude/skills ~/Downloads/upload --zip`, upload only the
   changed ones (Customize → Skills), then confirm with
   `python3 -m scripts.verify_desktop_registration <name> ...`.
