#!/usr/bin/env python3
"""Reminds the model of the change-to-github-epic skill when planning turns
into work, because a skill description alone is only best-effort routing.

Two events, one script (the event name comes from the hook input):

- UserPromptSubmit: the prompt starts with /openspec-propose (OpenSpec 2.x skill),
  /opsx:propose (OpenSpec 1.x command, kept for older installs) or /speckit.implement.
- PostToolUse (matcher Skill): the agent started openspec-propose itself, which
  submits no prompt.
- PostToolUse (matcher ExitPlanMode): a Claude Code plan was just approved.

It never blocks. It only adds context, and stays silent once the skill has
been used in the session.
"""
import json
import re
import sys

SKILL = "change-to-github-epic"

# Slash commands, anchored to the start of the prompt so a sentence that merely
# mentions them does not trigger.
PROPOSE_COMMANDS = re.compile(r"^\s*/(openspec-propose|opsx:propose)(?!\S)")
BUILD_COMMANDS = re.compile(r"^\s*/speckit\.implement(?!\S)")
PROPOSE_SKILL = "openspec-propose"

# Evidence the skill already ran: a Skill tool call, or the /<skill> slash command.
ALREADY_RAN = re.compile(
    r'"name"\s*:\s*"Skill"\s*,\s*"input"\s*:\s*\{\s*"skill"\s*:\s*"' + SKILL + r'"'
    r"|<command-name>/" + SKILL
)


def skill_already_ran(transcript_path):
    if not transcript_path:
        return False
    try:
        with open(transcript_path, encoding="utf-8", errors="replace") as f:
            return ALREADY_RAN.search(f.read()) is not None
    except OSError:
        return False


def proposal_reminder(data):
    """The reminder to add when an OpenSpec proposal starts, else None."""
    event = data.get("hook_event_name")
    typed = event == "UserPromptSubmit" and PROPOSE_COMMANDS.match(data.get("prompt", ""))
    invoked = (
        event == "PostToolUse"
        and data.get("tool_name") == "Skill"
        and data.get("tool_input", {}).get("skill") == PROPOSE_SKILL
    )
    if not (typed or invoked):
        return None
    return (
        "An OpenSpec change is being proposed. Before writing it, find the sub-issue it is for "
        "and name it in proposal.md; if the epic exists and no sub-issue describes the change, "
        f"add one. If there is no epic, offer the {SKILL} skill to create it. "
        "This is a reminder, not a block."
    )


def build_message(data):
    event = data.get("hook_event_name")
    reminder = proposal_reminder(data)
    if reminder:
        return reminder
    if event == "UserPromptSubmit" and BUILD_COMMANDS.match(data.get("prompt", "")):
        return (
            "The user is about to start building with /speckit.implement. Before running it, "
            f"offer the {SKILL} skill once: it turns the finished plan into a GitHub Epic with "
            "linked sub-issues and a wave roadmap. If the user declines or an epic already "
            "exists for this work, continue with the build."
        )
    if event == "PostToolUse" and data.get("tool_name") == "ExitPlanMode":
        return (
            f"A plan was just approved. Before making the first edit, offer the {SKILL} skill "
            "once to turn it into a GitHub Epic with linked sub-issues. If the user declines, "
            "continue with the build."
        )
    return None


def main():
    try:
        data = json.load(sys.stdin)
    except json.JSONDecodeError:
        return 0  # never break the session over a malformed payload

    message = build_message(data)
    if message is None or skill_already_ran(data.get("transcript_path")):
        return 0

    json.dump(
        {
            "hookSpecificOutput": {
                "hookEventName": data["hook_event_name"],
                "additionalContext": message,
            }
        },
        sys.stdout,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
