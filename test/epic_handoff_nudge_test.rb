# frozen_string_literal: true

require "test_helper"
require "json"
require "open3"
require "tempfile"

# Spec: openspec "epic-handoff", the reminder.
class EpicHandoffNudgeTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  HOOK = File.join(ROOT, "home/private_dot_claude/hooks/executable_epic-handoff-nudge.py")
  SKILL = "change-to-github-epic"

  def test_reminds_when_the_user_starts_a_proposal
    ["/openspec-propose add-digest", "/opsx:propose"].each do |prompt|
      assert_reminded_of_the_sub_issue send_prompt(prompt)
    end
  end

  def test_reminds_when_the_agent_starts_a_proposal
    assert_reminded_of_the_sub_issue invoke_skill("openspec-propose")
  end

  def test_stays_silent_when_a_change_is_applied
    assert_nil send_prompt("/openspec-apply-change")
    assert_nil send_prompt("/opsx:apply")
    assert_nil invoke_skill("openspec-apply-change")
  end

  def test_stays_silent_for_a_prompt_that_only_mentions_proposing
    assert_nil send_prompt("what does /openspec-propose do?")
    assert_nil send_prompt("/openspec-propose-something-else")
  end

  def test_still_reminds_at_the_other_handoffs
    assert_includes send_prompt("/speckit.implement"), SKILL
    assert_includes run_hook(hook_event_name: "PostToolUse", tool_name: "ExitPlanMode"), SKILL
  end

  def test_stays_silent_once_the_skill_has_run_in_the_session
    Tempfile.create("transcript") do |transcript|
      transcript.write(JSON.generate(name: "Skill", input: { skill: SKILL }))
      transcript.flush

      assert_nil send_prompt("/openspec-propose", transcript_path: transcript.path)
      assert_nil invoke_skill("openspec-propose", transcript_path: transcript.path)
    end
  end

  def test_the_tracked_settings_run_the_hook_on_skills_and_prompts
    base = JSON.parse(File.read(File.join(ROOT, "home/.chezmoitemplates/claude-settings.json")))
    on_skill = base.dig("hooks", "PostToolUse").select { |entry| entry["matcher"] == "Skill" }

    assert_includes commands(on_skill), "epic-handoff-nudge.py"
    assert_includes commands(base.dig("hooks", "UserPromptSubmit")), "epic-handoff-nudge.py"
  end

  private

  def send_prompt(prompt, **data)
    run_hook(hook_event_name: "UserPromptSubmit", prompt: prompt, **data)
  end

  def invoke_skill(skill, **data)
    run_hook(hook_event_name: "PostToolUse", tool_name: "Skill", tool_input: { skill: skill }, **data)
  end

  # The context the hook adds, or nil when it stays silent. It must never block.
  def run_hook(**data)
    output, status = Open3.capture2("python3", HOOK, stdin_data: JSON.generate(data))

    assert status.success?, "the hook exited with #{status.exitstatus}"
    return nil if output.empty?

    response = JSON.parse(output)
    assert_equal ["hookSpecificOutput"], response.keys
    assert_equal data[:hook_event_name], response.dig("hookSpecificOutput", "hookEventName")
    response.dig("hookSpecificOutput", "additionalContext")
  end

  def assert_reminded_of_the_sub_issue(context)
    refute_nil context, "no reminder was added"
    assert_includes context, "sub-issue"
    assert_includes context, SKILL
  end

  def commands(entries)
    entries.flat_map { |entry| entry["hooks"] }.map { |hook| File.basename(hook["command"]) }
  end
end
