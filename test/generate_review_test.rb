# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "json"

# Spec: openspec "eval-review-viewer".
class GenerateReviewTest < Minitest::Test
  include Sandbox

  SCRIPT = File.join(ROOT, "home/private_dot_claude/skills/skill-creator-plus/eval-viewer/generate_review.py")

  def test_output_with_a_closing_script_tag_stays_data
    assert_embedded_as_data "</script><script>alert(1)</script>"
  end

  def test_output_with_a_comment_opener_stays_data
    assert_embedded_as_data "<!--<script>"
  end

  private

  def assert_embedded_as_data(text)
    write(File.join(@dir, "workspace/run/outputs/report.html"), text)
    output, status = run_in(@dir, "python3", SCRIPT, "workspace", "--static", "review.html")
    assert status.success?, output

    json = File.read(File.join(@dir, "review.html"))[/^\s*const EMBEDDED_DATA = (.*);$/, 1]

    refute_includes json, "<"
    assert_equal text, JSON.parse(json).dig("runs", 0, "outputs", 0, "content")
  end
end
