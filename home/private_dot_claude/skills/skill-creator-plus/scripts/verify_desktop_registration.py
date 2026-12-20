#!/usr/bin/env python3
"""
Check whether skills are registered with Claude Desktop (Chat / Cowork), and
whether they have reached Claude Code's synced mirror. Read-only: it never
writes to Desktop's cache or to manifest.json.

Usage:
    python -m scripts.verify_desktop_registration <skill-name> [<skill-name> ...]

Why this exists: Desktop only loads skills registered on the user's account. An
uploaded skill is stored as a plugin in Desktop's cache, listed in
rpm/manifest.json with its files in rpm/<plugin-id>/skills/<name>/. The only
signal that an upload worked is the skill showing up there, so that's what this
checks.

It also compares each copy's content with the personal copy in
~/.claude/skills/<name>/ (the deployment target of the skill's home in the
dotfiles repo). A Desktop copy that differs from the personal copy is stale:
re-zip and re-upload. The synced mirror can differ only because no
new Claude Code session has started since the upload.

Exit code: 0 if every named skill is one of your uploads in Desktop's manifest
and its Desktop copy matches the personal copy, 1 if any is not or does not, 2 if
no Desktop plugin cache exists on this machine or its format is not recognized.
The Claude Code mirror and duplicate-copy findings are reported as notes, not
failures: that mirror only syncs when Claude Code starts.
"""

import hashlib
import json
import sys
from pathlib import Path

HOME = Path.home()

# macOS path is confirmed. The other two are educated guesses (see
# references/deployment-locations.md) and are only searched, never assumed.
DESKTOP_BASES = [
    HOME / "Library/Application Support/Claude/local-agent-mode-sessions",
    HOME / "AppData/Roaming/Claude/local-agent-mode-sessions",
    HOME / ".config/Claude/local-agent-mode-sessions",
]
CODE_SKILLS = HOME / ".claude/skills"
CODE_SYNCED = HOME / ".claude/plugins/synced"
IGNORED_FILES = {".DS_Store"}


def fingerprint(folder):
    """Short hash of a skill folder's file names and contents, so two copies
    can be compared. Ignores OS junk and Python caches."""
    h = hashlib.sha256()
    for p in sorted(folder.rglob("*")):
        if p.is_file() and p.name not in IGNORED_FILES and "__pycache__" not in p.parts:
            h.update(str(p.relative_to(folder)).encode() + b"\0")
            h.update(p.read_bytes() + b"\0")
    return h.hexdigest()[:12]


def load_manifest(path):
    try:
        return json.loads(path.read_text()).get("plugins", [])
    except (OSError, ValueError):
        return []


def find_bundles():
    """Every <base>/<id>/<id>/rpm/ that has a manifest.json."""
    return sorted(m.parent for base in DESKTOP_BASES if base.is_dir()
                  for m in base.glob("*/*/rpm/manifest.json"))


def is_own_upload(entry):
    """Is this manifest entry a skill you uploaded or authored yourself?"""
    return entry.get("isOwnUpload") is True and entry.get("installedBy") == "user"


def synced_skill_dirs(root=None):
    """{skill name: folder} of Claude Code's synced copies. A new version can land
    beside the old one as <plugin>~g2, ~g3, ..., so keep the highest number."""
    found = {}
    for skill_md in (root or CODE_SYNCED).glob("*/*/skills/*/SKILL.md"):
        _, _, number = skill_md.parents[2].name.partition("~g")
        generation = int(number) if number.isdigit() else 1
        name = skill_md.parent.name
        if name not in found or generation > found[name][0]:
            found[name] = (generation, skill_md.parent)
    return {name: folder for name, (_, folder) in found.items()}


def format_problems(bundle):
    """Why this manifest can't be trusted, as a list of messages (empty if fine).
    The format is internal to Desktop, so a renamed field must be reported
    instead of silently making your uploads look like someone else's."""
    try:
        plugins = json.loads((bundle / "manifest.json").read_text())["plugins"]
        problems = []
        for e in plugins:
            name, kind = e.get("name", "?"), e.get("marketplaceKind")
            if kind is None:
                problems.append(f"{name}: no marketplaceKind field")
            elif is_own_upload(e):
                if not any((bundle / e["id"] / "skills").glob("*/SKILL.md")):
                    problems.append(f"{name}: your upload, but no skills/*/SKILL.md")
            elif kind == "account_uploads" and e.get("isOwnUpload") is not False:
                problems.append(f"{name}: an upload, but isOwnUpload={e.get('isOwnUpload')!r}, "
                                f"installedBy={e.get('installedBy')!r}")
        return problems
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as err:
        return [f"manifest.json can't be read as expected ({type(err).__name__}: {err})"]


def report_format_problems(bundles):
    """Print every format problem. True if there were any."""
    found = [(b, p) for b in bundles for p in format_problems(b)]
    for bundle, problem in found:
        print(f"⚠️  {bundle}: {problem}")
    if found:
        print("Desktop's format may have changed, so no verdict is possible. "
              "Update scripts/verify_desktop_registration.py.")
    return bool(found)


def account_skills(bundle):
    """{skill name: (manifest entry, skill folder)} for your own uploads."""
    found = {}
    for entry in load_manifest(bundle / "manifest.json"):
        if is_own_upload(entry):
            for skill_md in (bundle / entry["id"] / "skills").glob("*/SKILL.md"):
                found[skill_md.parent.name] = (entry, skill_md.parent)
    return found


def main():
    names = sys.argv[1:]
    if not names or any(n.startswith("-") for n in names):
        print(__doc__)
        return 1

    bundles = find_bundles()
    if not bundles:
        print("No Claude Desktop plugin cache found on this machine "
              "(Desktop not installed, or agent mode never used). Nothing to verify.")
        return 2
    if report_format_problems(bundles):
        return 2

    synced_dirs = synced_skill_dirs()

    all_ok = True
    stale = False
    for bundle in bundles:
        print(f"Desktop plugin cache: {bundle}")
        entries = account_skills(bundle)
        for name in names:
            if name not in entries:
                all_ok = False
                print(f"  ❌ {name}: not among your uploads")
                continue
            entry, folder = entries[name]
            print(f"  ✅ {name}: registered (updated {entry.get('updatedAt')})")
            personal_dir = CODE_SKILLS / name
            if (personal_dir / "SKILL.md").exists():
                if fingerprint(folder) == fingerprint(personal_dir):
                    print("     content matches the personal copy")
                else:
                    stale = True
                    print("  ❌ " + name + ": Desktop copy DIFFERS from the personal copy. "
                          "The personal copy is the source (dotfiles repo), so the account "
                          "copy is stale: re-zip and re-upload (package_skill.py --zip).")

    print("\nClaude Code (synced mirror and personal copies):")
    for name in names:
        in_sync = name in synced_dirs
        personal = (CODE_SKILLS / name / "SKILL.md").exists()
        print(f"  {name}: synced mirror {'yes' if in_sync else 'not yet'}"
              f"; personal copy {'yes' if personal else 'no'}")
        if in_sync and personal:
            print("    note: both load, under different names. /" + name + " runs the personal "
                  "copy; /" + name + ":" + name + " runs the synced one.")
            if fingerprint(synced_dirs[name]) != fingerprint(CODE_SKILLS / name):
                print("    note: synced mirror content DIFFERS from the personal copy. The "
                      "mirror syncs when Claude Code starts; go by the Desktop result above.")

    if not all_ok:
        print("\nNot registered means: upload the zip via Customize > Skills > + > "
              "Create skill > Upload a skill. Do not copy folders into the bundle "
              "or edit manifest.json; neither registers anything.")
    return 0 if (all_ok and not stale) else 1


if __name__ == "__main__":
    sys.exit(main())
