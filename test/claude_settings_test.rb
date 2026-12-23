# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "json"

# Spec: openspec "claude-settings".
class ClaudeSettingsTest < Minitest::Test
  include Sandbox

  SCRIPT = File.join(ROOT, "home/private_dot_claude/modify_settings.json")
  BRACES = "echo {{ .chezmoi.homeDir }}"

  def test_template_text_in_the_base_is_written_literally
    assert_equal({ "command" => BRACES }, build)
  end

  def test_keeps_the_live_auto_mode_block
    write(File.join(@dir, "dest/settings.json"), JSON.generate(autoMode: { "allow" => ["x"] }, other: 1))

    assert_equal({ "allow" => ["x"] }, build["autoMode"])
  end

  def test_the_tracked_base_defaults_to_sonnet_at_high_effort
    base = JSON.parse(File.read(File.join(ROOT, "home/.chezmoitemplates/claude-settings.json")))

    assert_equal "claude-sonnet-5-6", base["model"]
    assert_equal "high", base.dig("modelSettings", "claude-sonnet-5-6", "effortLevel")
  end

  private

  def build
    write(File.join(@dir, "source/modify_settings.json"), File.read(SCRIPT))
    write(File.join(@dir, "source/.chezmoitemplates/claude-settings.json"), JSON.generate(command: BRACES))
    FileUtils.mkdir_p(File.join(@dir, "dest"))
    output, status = run_in(@dir, "chezmoi", "--source", File.join(@dir, "source"),
                            "--destination", File.join(@dir, "dest"),
                            "cat", File.join(@dir, "dest/settings.json"))
    assert status.success?, output
    JSON.parse(output)
  end
end
