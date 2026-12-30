# Dotfiles

My macOS dev environment, managed with [chezmoi](https://www.chezmoi.io/): shell, git and its hooks,
Homebrew, Ruby, VS Code, Ghostty, SSH, and Claude Code config, skills and hooks. The repo lives at
`~/Developer/personal/dotfiles`; `home/` is the chezmoi source root (set by `.chezmoiroot`).

[New machine](#set-up-a-new-machine) · [Daily workflow](#daily-workflow) ·
[What's managed](#whats-managed) · [Shell](#shell) · [Git hooks](#git-hooks) ·
[Claude Code](#claude-code) · [Dev environment](#dev-environment) ·
[Version policy](#version-policy) · [Editor](#editor) · [Code in this repo](#code-in-this-repo) ·
[Shell scripts](#shell-scripts) · [Reference](#reference) · [History](#history-and-gotchas)

## Set up a new machine

1. `xcode-select --install` (if prompted).
2. Install Homebrew:
   ```sh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
3. Copy the SSH key to `~/.ssh/id_ed25519` (it is not in this repo) and load it; the first apply
   clones the private `brand-tokens` skill over SSH:
   ```sh
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```
4. Clone and apply. You're asked once for your 42 login, your 42 and personal emails, and optionally
   a work organization and its email, kept in `~/.config/chezmoi/chezmoi.toml` and never committed. The apply also runs the
   [setup scripts](#whats-managed); their `brew bundle` installs VS Code too when `code` is not on
   `PATH`.
   ```sh
   git clone https://github.com/Y-O-W/dotfiles.git ~/Developer/personal/dotfiles
   brew install chezmoi
   chezmoi init --apply --source ~/Developer/personal/dotfiles
   ```
5. Finish by hand:
   - `gh auth login`, for the git credential helper and `$GITHUB_USERNAME`.
   - `git config --local agent.protectMain true` in this repo ([protect-main](#git-hooks)).
   - Install Claude Code with its native installer, which updates itself, then run `claude` to
     sign in:
     ```sh
     curl -fsSL https://claude.ai/install.sh | bash
     ```
   - `/auto-mode-setup` in a Claude Code session in the repo that needs it
     ([`autoMode`](#claude-code)).

Out of scope: Mac App Store apps and Rosetta.

## Daily workflow

```sh
cd ~/Developer/personal/dotfiles
bin/sync-dotfiles                    # 1. report local drift (changes nothing)
bin/sync-dotfiles <path>…            # 2. pull the drift you want to keep (or --all)
git switch -c <branch>               # 3. commit on a branch, push, open a PR
git pull --rebase && chezmoi apply   # 4. after merging: update this machine
git sweep                            # 5. delete merged local branches
```

- **Sync first.** An edit made directly on a target (`~/.zshrc`) is lost at the next apply unless
  pulled into the source. JSON is compared as data, so key-order changes are ignored.
  `~/.claude/settings.json` is a special case, see [Claude Code](#claude-code).
- **`main` is protected:** every change goes through a PR; GitHub deletes the branch on merge.
- **After `brew install` or `uninstall`:** `brew bundle dump --file="$HOME/.Brewfile" --force`,
  then `bin/sync-dotfiles ~/.Brewfile`. The dump records what is installed, so to drop a package,
  uninstall it; deleting its line alone doesn't last.
- **"config file template has changed":** run `chezmoi init`.

## What's managed

| Source (under `home/`) | Target, purpose |
|---|---|
| `dot_zshrc`, `dot_zprofile`, `dot_aliases` | shell config, login env, aliases ([Shell](#shell)) |
| `dot_gitconfig.tmpl`, `dot_gitconfig-work.tmpl`, `dot_gitignore_global` | git config; if a work organization is set, its email under `~/Developer/work/<org>/` via `includeIf`; global ignore |
| `dot_git-hooks/` | four global [git hooks](#git-hooks) |
| `dot_shellcheckrc` | `~/.shellcheckrc` for the [shell script](#shell-scripts) checks |
| `dot_config/ghostty/config.ghostty` | Ghostty, the default terminal since 2026-12-20 (Terminal.app is the fallback); machine-only overrides go in an untracked `~/.config/ghostty/local.ghostty` |
| `dot_irbrc`, `dot_pryrc`, `dot_rspec` | IRB, Pry, RSpec |
| `dot_vimrc.tmpl`, `dot_vim/plugin/stdheader.vim` | Vim (42 Norm) and the 42 header plugin |
| `dot_Brewfile`, `dot_ruby-version`, `dot_rbenv/default-gems` | Homebrew snapshot, pinned rbenv Ruby, gems for every new Ruby |
| `dot_rails-templates/rails_new.rb` | template for the `rails-new` alias |
| `private_dot_ssh/private_config` | `~/.ssh/config` (0600) |
| `private_dot_claude/` | `~/.claude/` ([Claude Code](#claude-code)) |
| `private_Library/…/Code/User/settings.json` | VS Code settings ([Editor](#editor)) |
| `private_Library/LaunchAgents/com.yowfactor.obsidian-check.plist.tmpl` | starts the vault's `check_scheduled.rb` at login and daily; it runs the checks once a quarter (errors: `~/Library/Logs/obsidian-check.err.log`) |
| `.chezmoiscripts/` | setup scripts: oh-my-zsh and plugins (once); `brew bundle` with `postgresql@17` on port 5433, Ruby, brand-tokens gems, LaunchAgent load (each when its input changes) |
| `.chezmoiexternal.toml` | the `brand-tokens` skill at a pinned tag |
| `.chezmoitemplates/claude-settings.json` | tracked base of `~/.claude/settings.json` |

Not managed: everything outside `home/`, such as `bin/`, `lib/`, `test/`, `openspec/`, `vendor/` and
`README.md`. Untracked on purpose: Claude Code's caches
(`~/.claude/{skills,plugins}/synced/`), its trash (`~/.claude/skills/.trash/`) and runtime state.
`home/.chezmoiignore` skips `.DS_Store` and `__pycache__`.

## Shell

- **oh-my-zsh** with `zsh-syntax-highlighting` (kept last in `plugins=`), and the Starship prompt.
  `zsh-autosuggestions` is cloned by the setup script but not loaded, on purpose: its grey inline
  suggestions are distracting. `omz update` skips both custom plugins; `bin/update-dev-versions`
  updates them.
- **Project `bin/` and `node_modules/.bin`** join the *end* of `PATH` while you're in the
  directory, so a repo can't shadow `git` or `ls`. Run a project command that shares a global name
  as `bin/<cmd>` or `npx <cmd>`; `rails` finds the app's `bin/rails` itself.
- **Startup** is about 0.2 s: `rbenv init --no-rehash`, and `$GITHUB_USERNAME` comes from a cache
  refreshed in the background at most daily.
- Under Claude Code (`$CLAUDECODE`), `cp`/`mv` don't prompt and no pager or editor opens.

## Git hooks

Global, config-based hooks (git ≥ 2.54): a `[hook "<name>"]` block in `home/dot_gitconfig.tmpl`
per script in `~/.git-hooks/`. They run alongside a repo's own hooks; `core.hooksPath` stays unset.

| Hook | Event | Runs in | Blocks |
|---|---|---|---|
| `strip-ai-trailers` | `commit-msg` | every repo | nothing; removes Claude/Anthropic `Co-Authored-By:` and "Generated with Claude" lines, keeps human co-authors |
| `protect-main` | `pre-push` | repos with `agent.protectMain=true` | any push to `main`/`master` |
| `scan-staged-secrets` | `pre-commit` | every repo | a secret `gitleaks` finds in the staged changes |
| `lint-shell` | `pre-commit` | every repo | `shellcheck` warnings in staged shell scripts; new scripts that break the [conventions](#shell-scripts) |

- **strip-ai-trailers:** `attribution.commit = ""` in Claude Code only changes what the model is
  offered, not a message it writes; this enforces it for every tool that commits.
- **protect-main:** GitHub Free can't protect branches on private repos. Public repos get a
  ruleset, but this repo's has an admin bypass (`always`) that also lets an agent using your
  credentials push to `main` or merge past a failing check, so it uses the hook too. The opt-in
  lives in untracked `.git/config`; `bin/newrepo` sets it for new private repos. Merging a PR on
  GitHub never runs `git push`.
- **scan-staged-secrets:** private repos on the Free plan get no GitHub secret scanning, so this is
  their only scan. Output is redacted. A missing or failing `gitleaks` warns and lets the commit
  through. False positive: add the printed fingerprint to the repo's `.gitleaksignore`.

Limits: an older git ignores `[hook]` silently, `--no-verify` skips every hook, and existing
history is never scanned. To add a hook: a script in `home/dot_git-hooks/` plus a `[hook]` block.

## Claude Code

`home/private_dot_claude/` deploys to `~/.claude/`:

- **`settings.json`:** hook wiring, and deny rules for `git push` to `main`/`master`.
- **`CLAUDE.md`:** global rules that can't be inferred, each with its reason, incident and date.
- **`hooks/`:** `shell-write-guard.py` ([Shell scripts](#shell-scripts)), `skill-usage-tracker.py`
  (logs skill use, suggests a review every 10 uses), `epic-handoff-nudge.py` (reminds of the
  `change-to-github-epic` skill when a change is proposed or a plan is approved; never blocks).
- **`skills/`:** every personal skill as a tracked copy; Desktop uploads and `synced/` are derived,
  not backups. Vendored skills (`kepano/obsidian-skills`) record their source in
  `vendor/kepano-obsidian-skills/UPSTREAM.md`.

**`settings.json` is built, not copied.** `modify_settings.json` combines the tracked base
(`home/.chezmoitemplates/claude-settings.json`) with the live file's `autoMode` block. That block
stays out of git: Claude Code reads it only from `~/.claude/settings.json`, and `/auto-mode-setup`
fills it with one project's facts. Scope its entries to that project by name, and keep
`"$defaults"` in each list or the built-in rules drop out. Change the base by hand or with
`bin/sync-dotfiles ~/.claude/settings.json`, never `chezmoi re-add`. Invalid live JSON fails the
apply rather than being overwritten.

**Default model:** the tracked base sets `model` and, under `modelSettings`, that model's effort
level. An apply resets what `/model` or `/effort` saved for them, so change both in the base.

**`brand-tokens` is an external.** It is cloned from `github.com/Y-O-W/brand` at a pinned tag; that
repo is its home, so don't `chezmoi add` or edit it in place. To upgrade, change the tag (twice) in
`.chezmoiexternal.toml` and run `chezmoi apply --refresh-externals`.

Skills that exist only on the Claude account:
`cd ~/.claude/skills/skill-creator-plus && python3 -m scripts.check_skill_backup` (add `--harvest`
to copy them out of Desktop's cache).

## Dev environment

- **Ruby:** the global pin is `home/dot_ruby-version`; existing apps keep their own.
  `rbenv-default-gems` installs the gems in `~/.rbenv/default-gems` (now `ruby-lsp`, which the
  Claude Code `ruby-lsp` plugin needs) into every Ruby after `rbenv install`. A failing gem only
  prints an error, so check with `gem list ruby-lsp` after a bump. Rubies installed before the
  plugin need a manual `RBENV_VERSION=<version> gem install <gem>`.
- **PostgreSQL:** 17 on port 5433 for new apps, beside `postgresql@15` on 5432. `rails-new my_app`
  runs `rails new -d postgresql -m ~/.rails-templates/rails_new.rb`, which sets `port: 5433`.
- **`bin/update-dev-versions`** (run it on a branch; it commits):
  - Applies the latest Ruby patch in the pinned line (installed before the pin moves), Homebrew
    upgrades (unversioned formulae such as `node` can jump a major version), the oh-my-zsh plugin
    updates and a fresh Brewfile snapshot.
  - Only reports Ruby minor or major bumps, PostgreSQL major bumps (need `pg_upgrade` or a dump
    and restore) and Rails (pinned per project).

## Version policy

This applies to all my repos; `dotfiles` is where it is written down
([#84](https://github.com/Y-O-W/dotfiles/issues/84)). It covers every tool and library a repo
installs, configures or can't work without. Ask in this order; the first yes decides.

| Category | It is in it when | Rule |
|---|---|---|
| **Lockfile** | the code imports it | A lockfile records the version, which moves through a pull request. |
| **Pinned** | a new version changes a file it generates for committing, or the result of a required check, or a new major needs a manual migration | A tracked file names an exact version, or a version line with the reason. It is raised regularly, by a commit. |
| **Latest** | none of these | No pin. |

A pin applies **only where the shared result is produced**. A tool that matters to a required check
is pinned in CI, and the Mac may run something newer, so a local run can disagree with CI. A file
that only records what a machine has, such as the Brewfile snapshot, is not a generated result.

### This repo

Everything is **latest** unless a table below lists it. That covers the Brewfile (formulae, casks,
VS Code extensions, `uv` tools and npm globals) and these, installed outside it:

| Tool | Installed by | Updated by |
|---|---|---|
| Xcode Command Line Tools | [setup](#set-up-a-new-machine) step 1 | macOS Software Update |
| Homebrew | setup step 2 | `brew update` |
| VS Code | `brew bundle`, when `code` is missing | itself |
| Claude Code | setup step 5 | itself |
| Claude Code plugins | Claude Code, as listed in the settings base | Claude Code |
| oh-my-zsh and its two plugins | setup script | `omz update`; the plugins by `bin/update-dev-versions` |
| `rails` and `ruby-lsp` gems | setup script and `rbenv-default-gems`, per Ruby | `gem update`, by hand |

`python-tk@3.14` and `openssl@3` stay on those lines, although Homebrew has 3.15 and 4. The
default model in the Claude Code settings is a setting, not a tool ([Claude Code](#claude-code)).

**Pinned:**

| Tool | Pin | Recorded in | Why |
|---|---|---|---|
| Ruby | exact | `home/dot_ruby-version`, for the Mac and CI | runs the code and its tests |
| PostgreSQL | lines 15 and 17 | `home/dot_Brewfile` | a new major needs `pg_upgrade` or a dump and restore |
| Node | line 26, in CI | `ci.yml` | runs OpenSpec there |
| chezmoi | exact, in CI | `ci.yml` | the tests run it |
| GitHub Actions | major line; `setup-uv` exact | `.github/workflows/` | they run the required checks; a major tag is meant to bring no breaking change |
| `brand-tokens` skill | tag | `home/.chezmoiexternal.toml` | it generates token files that are committed |
| Obsidian skills | commit | `vendor/kepano-obsidian-skills/UPSTREAM.md` | their files are committed here |
| Spec gate and preset, in other repos | commit of `main` | their workflow and `openspec/config.yaml` | they decide a required check |
| OpenSpec | **not exact yet:** `^2` in CI, none on the Mac | `ci.yml` | generates the committed skills, so it needs one exact version on both ([#87](https://github.com/Y-O-W/dotfiles/issues/87)) |
| `uv` | **none yet** in CI | [#158](https://github.com/Y-O-W/dotfiles/issues/158) | runs tests in a required check |
| `python3` | **none yet** in CI | [#158](https://github.com/Y-O-W/dotfiles/issues/158) | runs tests in a required check |
| `shellcheck` | **none yet** in CI | [#158](https://github.com/Y-O-W/dotfiles/issues/158) | lints in a required check |

This Mac also has a standalone `uv` in `~/.local/bin`, which comes first on `PATH` and which
nothing here updates ([#158](https://github.com/Y-O-W/dotfiles/issues/158)). A new machine gets
`uv` from `brew bundle`.

**Lockfile:**

| Libraries | Lockfile |
|---|---|
| `minitest`, `rake` | `Gemfile.lock` |
| the gems of the `brand-tokens` scripts | the `Gemfile.lock` of its own repo |
| `pandas`, `openpyxl` (skill scripts) | **none yet** ([#158](https://github.com/Y-O-W/dotfiles/issues/158)) |

## Editor

VS Code is the editor; Claude Code in Ghostty does most of the editing, so VS Code is mainly for
reading code, reviewing the agent's diffs and running a single test by hand.

- **Extensions** are the `vscode` lines in the Brewfile and come back with `brew bundle`. Add or
  remove them in VS Code, then refresh the snapshot ([Daily workflow](#daily-workflow)); a line
  deleted by hand doesn't last. VS Code and its extensions update themselves while it is open.

  | Extension | For |
  |---|---|
  | `shopify.ruby-lsp` | Ruby: navigation, diagnostics, formatting on save (the `[ruby]` formatter) |
  | `marcoroth.herb-lsp` | ERB: Herb language server and linter |
  | `bradlc.vscode-tailwindcss` | Tailwind classes; `erb` is a default language, so no `includeLanguages` |
  | `anthropic.claude-code` | Claude Code: diffs in the editor, selection shared with the CLI |
  | `openai.chatgpt`, `openai.codex-audio` | Codex, the second coding agent (CLI: the `codex` cask); `codex-audio` comes with it |
  | `ms-ossdata.vscode-pgsql` | PostgreSQL; `savePassword` is off so no password lands in the tracked settings |
  | `ms-python.*` (4), `quarto.quarto` | Python, Quarto |

- **`/ide`** connects a Claude Code session in Ghostty to VS Code, but only to a window that has
  the session's folder open (`code .` first, then `claude` in the same folder). In VS Code's own
  terminal it connects without `/ide`. The extension listens on localhost and writes its port to
  `~/.claude/ide/<port>.lock`.
- **Settings:** `chat.disableAIFeatures` turns off VS Code's built-in AI, since the agent is Claude
  Code. `terminal.external.osxExec` opens Ghostty. Extensions write to `settings.json` too
  (`claudeCode.*`), so run `bin/sync-dotfiles` before an apply.
- **Claude Code's view of Ruby** comes from the `ruby-lsp` plugin, not from VS Code: it starts
  the `ruby-lsp` gem of the folder's Ruby ([Dev environment](#dev-environment)).

## Code in this repo

New code is **Ruby** (shell for what runs on the machine itself), specified with [OpenSpec](https://github.com/Fission-AI/OpenSpec) and developed
test-first with **Minitest**. `AGENTS.md` gives agents the same rules.

```sh
bundle install                       # once per clone and after a Ruby bump
bundle exec rake                     # validate the specs, then run the tests
bundle exec rake test                # tests only
```

1. **Spec:** explore the user story, then create its epic and sub-issues
   (`/change-to-github-epic`). Propose a change for one with `/openspec-propose`; it lands in
   `openspec/changes/`. Its `proposal.md` names the epic and issue with the lines
   `Epic: #<number>` and `Issue: #<number>`.
2. **Approve:** the owner reads it and runs `bin/spec-gate approve <change>`.
3. **Test:** write the failing test in `test/<path>_test.rb`.
4. **Code:** implement in `lib/<path>.rb` until it passes. Commands in `bin/` stay thin.
5. **Archive** the change with `/openspec-archive-change`, which updates `openspec/specs/`, in the
   same pull request. Until then `check` still lists the files.
6. **Update the issue and epic:** before the pull request is offered for merge, tick what was met,
   correct what the build changed and comment on both. Verifying and archiving do not finish it.
   Then revise the epic's open sub-issues that the build affects.

`test/conventions_test.rb` fails on a `lib/` file without a test, and on a file that isn't Ruby,
shell (`sh`, `bash`, `zsh`) or one of the environment's file types, judged by extension and
shebang. The list is in `lib/conventions.rb`. CI (`.github/workflows/ci.yml`) runs `rake` on every PR, on Ubuntu and macOS. It can't check that
the test came first.

### Approval gate

Any code or config change needs an OpenSpec change the owner has signed, whether or not behaviour
changes. A signed change counts only in the pull request that archives it, so implement and archive
it together, and split large work into several changes. Free to edit: `LICENSE`, `README.md` (not under a hidden folder, `skills/`, `home/` or
`openspec/`) and the files in `openspec/changes/` and `openspec/waivers/`. Every other file needs
approval, other documentation included. Main specs change only through an archive. The agent
never signs.

**An approval is used once.** An archived change and a waiver that are on `main` are finished:
editing or deleting them, or adding to an archived change's folder, needs approval too. A change
name is used once, and `approve` refuses one that is already archived.

**A plan names its issue.** A change's `proposal.md` holds a line `Issue: #<number>` or
`Issue: <owner>/<repo>#<number>`; without it `approve` refuses the change and `check` does not
count it. Whether the issue exists is not checked. A waiver needs none.

```sh
bin/spec-gate check [--base <ref>] [--head <ref>]   # what still needs approval (base: origin/main)
bin/spec-gate approve <change>                      # sign a change's plan, then commit approval.sig
bin/spec-gate waive "<reason>" [--base <ref>]       # for a small fix: commit it, sign, commit the waiver
```

`check` judges commits, not the working tree. Ticking a task keeps a plan's signature; any other
edit of the plan needs a new one. A waiver stops counting when a file it covers changes.
`.github/workflows/spec-gate.yml` runs `check` on every PR with the code and keys from `main`.
Require `spec-gate` in `protect-main` only together with "require branches to be up to date": a
passing check is not run again when `main` moves, so one signature could pass two PRs.
A public repo also needs an Actions policy (Settings, Actions, Policies) that allows
`pull_request_target`, and only that, for `.github/workflows/spec-gate.yml`. Without it GitHub
blocks the run and no check appears on the PR.

**Another repository** runs the same gate by calling that workflow. Add this there as
`.github/workflows/spec-gate.yml`, and its own `openspec/allowed_signers`:

```yaml
name: Spec gate
on:
  pull_request_target:
    branches: [main]
permissions:
  contents: read
jobs:
  spec-gate:
    uses: Y-O-W/dotfiles/.github/workflows/spec-gate.yml@<full commit hash>
```

Pin a commit that is on the `main` of dotfiles: one that only a branch holds can disappear, and the
check then never passes. Raising the pin there needs approval like any change. Require the check as
`spec-gate / spec-gate`. A public repository needs the Actions policy above, naming its own file; a
private one needs none. The pull request that adds the file is not checked, so merge it before
requiring the check.

**The shared rules** for changes are the OpenSpec preset `presets/spec-gate.yaml`: the epic and
issue lines, the failing test first where there is behaviour to test, and the apply and archive
guidance. `openspec/config.yaml` here links it by path. Another repository links it with OpenSpec
2.4.0 or later:

```sh
openspec preset add spec-gate https://github.com/Y-O-W/dotfiles   # pins the latest commit of main
openspec preset update                                           # later: move to the newest one
```

Changes created from then on get these rules, followed by the repository's own. The pin is kept in
`openspec/config.yaml`, so adding or raising it needs approval there. The rules are advice to the
agent: linking the preset does not switch the gate on, the workflow and the required check do.

**The approval key**, once. Give it a passphrase and use it for nothing else:

```sh
ssh-keygen -t ed25519 -f ~/.ssh/spec_approval -C spec-approval
echo "owner namespaces=\"spec-gate\" $(cut -d' ' -f1,2 ~/.ssh/spec_approval.pub)" >> openspec/allowed_signers
```

Never add it to an SSH agent, and never make it a 1Password SSH Key item: signing refuses a key
that an agent holds. The passphrase may be kept in 1Password as an ordinary item. `SPEC_GATE_KEY`
points at a key elsewhere. A lost key means adding a new one in a PR merged with the admin bypass.

**The admin bypass** of the `protect-main` ruleset is kept on purpose, as that way back from a lost
key. It overrides every check, `spec-gate` included, for anything using your login, so merge past a
failing check for no other reason.

**Another language** only if Ruby can't do the job: add the file and the reason to
`test/exceptions.txt`. The Python that predates the rule is in `test/grandfathered.txt`; remove a
line once that script is rewritten.

- `.ruby-version` is a symlink to `home/dot_ruby-version`, so the repo and the machine share one pin.
- OpenSpec is installed globally with npm (`npm "@fission-ai/openspec"` in the Brewfile). Its skills
  for this repo are in `.agents/skills/`, linked from `.claude/skills/`. After an upgrade, run
  `openspec update`.

## Shell scripts

Conventions for every shell script on this machine (`bin/`, hooks, one-off tools). `shellcheck`
enforces what a linter can decide; the rest is here because no tool checks it.

| Topic | Rule |
|---|---|
| Language | Bash for anything with logic; POSIX `#!/bin/sh` only for tiny hooks that must run anywhere (`dot_git-hooks/`). Past about 100 lines, or to parse JSON or use real data structures, write [Ruby](#code-in-this-repo). |
| Shebang | `#!/usr/bin/env bash` (or `#!/bin/sh`), never `#!/bin/bash`, so a Homebrew bash is used when there is one. |
| Bash version | Bash 3.2, the stock `/bin/bash` that `env bash` falls back to. No `mapfile`/`readarray`, associative arrays, `${var,,}`, `&>>` or `\|&`. Check with `/bin/bash -n script`. |
| Name | A command (`bin/`) has **no extension**, in kebab-case: `newrepo`, `sync-dotfiles`. A file that is only `source`d is a library: `.sh`, not executable, no `set` flags. |
| Header | Shebang, a comment block (what it does, usage, side effects, env overrides) that `--help` prints, then `set -euo pipefail`. |
| Errors | A `die()` printing `<script>: <message>` to stderr, exit 1; exit 2 for a usage error. Check each dependency with `command -v` first. |
| Safety | Quote every expansion. `[[ ]]` over `[ ]`. `local` in functions. `mktemp` plus `trap ... EXIT`, so a failed run leaves nothing half-built. `--` before user arguments. `printf` over `echo` for data. Guard `"${arr[@]}"` with a length test (bash 3.2 with `set -u` fails on an empty array). |
| Lint | `shellcheck` clean; a `# shellcheck disable=SCxxxx` needs a reason on the same line. Format by hand (2 spaces); `shfmt` would rewrite the aligned one-line `case` arms. |

**Testing.** `bundle exec rake` covers shell scripts in two ways, locally and in CI:

- A test runs `shellcheck --severity=warning` on every `sh` and `bash` script and `.sh`/`.bash`
  library in the repo, except chezmoi templates.
- A test that runs a script includes `Sandbox` (`test/sandbox.rb`), which puts `/bin/bash` first on
  `PATH`: 3.2 on macOS, even with a Homebrew bash installed, and a current bash on Ubuntu. Only the
  lines a test executes are checked on 3.2.

**Exceptions.** Files chezmoi runs or names (`.chezmoiscripts/*.sh.tmpl`, `executable_*`) keep the
names chezmoi needs. Don't restyle a `.chezmoiscripts` file: a content change makes it re-run.
That includes the shebang: the scripts that start with `#!/bin/bash` keep it, despite the table above.

**Enforcement,** both with `shellcheck --severity=warning`:

- `shell-write-guard.py`, a Claude Code `PreToolUse` hook on `Write` and `Edit`, denies the call
  before the file is written, so the agent can retry. New scripts: shebang and `executable_*.sh`
  name. Any shell file: only findings the call *introduces*, so legacy scripts stay editable. It
  can't see the file mode, files written through Bash, or edits outside Claude.
- `lint-shell`, the `pre-commit` hook, is the backstop: shellcheck on every staged shell script, and
  the shebang and name rules (including plain versus executable) on new ones.

## Reference

| Command | What it does |
|---|---|
| `chezmoi edit <file>` / `chezmoi cd` | edit the source, then `chezmoi apply` |
| `chezmoi diff` | preview what an apply would change |
| `chezmoi apply` | write the source to `$HOME` and run due setup scripts |
| `chezmoi status` | targets that differ from the source (`R`: a setup script is due) |
| `chezmoi unmanaged <path>…` | untracked files under a path (always give a path) |
| `bin/sync-dotfiles [<path>… \| --all]` | report or pull local drift |
| `bin/update-dev-versions` | bump versions ([Dev environment](#dev-environment)) |
| `bin/newrepo <name> --public\|--private --purpose "<one line>"` | create a GitHub repo set up for an AI coding agent |

**`bin/newrepo`** creates `./<name>` with a README, a baseline `.gitignore`, a LICENSE (public
only), `AGENTS.md` (the name, the purpose and `templates/newrepo/agents.md`), a one-line
`CLAUDE.md` and OpenSpec. The first commit also puts the repo under the
[approval gate](#approval-gate): the shared preset, the workflow that calls the gate and the
`allowed_signers` of dotfiles, all from one commit of its `main`. It then creates the GitHub repo,
with the purpose as its description and auto-delete of merged PR branches.

- **Public:** the Actions policy that lets the gate run, and a ruleset that requires a pull request
  and `spec-gate / spec-gate` on an up-to-date branch, with the admin bypass. If GitHub refuses
  one of the two, the other is still tried and `newrepo` fails, naming what is not set.
- **Private:** the files and [protect-main](#git-hooks) only. GitHub Free cannot require the check.

It needs OpenSpec 2.4.0 or later and a network, also with `--local-only`. See `--help` for options.

**Dev server ports:** Rails 3000 · Next.js 3001 (`next dev -p 3001`, to avoid Rails) · Vite 5173 ·
Django 8000 · Flask 5000 (AirPlay Receiver may hold it; then 5001) · Vue CLI/Webpack 8080 ·
Angular 4200 · PostgreSQL 5432 (`@15`) and 5433 (`@17`) · Redis 6379.

## History and gotchas

- Forked from [`lewagon/dotfiles`](https://github.com/lewagon/dotfiles); detached since 2026-11.
- Moved from a hand-rolled `install.sh` to chezmoi on 2026-07-14.
- `skill-creator` was retired for `skill-creator-plus`; it remains in git history.
- chezmoi treats a bare `run_` prefix as a script (use `literal_`) and drops zero-byte files
  unless prefixed `empty_`.
