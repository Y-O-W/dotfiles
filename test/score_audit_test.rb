# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "json"

# Spec: openspec "feed-audit-scoring".
class ScoreAuditTest < Minitest::Test
  include Sandbox

  SCRIPT = File.join(ROOT, "home/private_dot_claude/skills/shopping-feed-audit/scripts/score_audit.py")
  # "AB 123", "CD,4" and 12" as feed_audit.py writes them.
  IDS = ["AB 123", '"CD,4"', '"12"""'].freeze

  def test_ids_with_spaces_commas_and_quotes_are_matched_whole
    write(File.join(@dir, "audit/product_ids.txt"), IDS.map { |id| "#{id}\n" }.join)
    write(File.join(@dir, "audit/issues.csv"),
          "id,attribute,code,severity\n#{IDS.map { |id| "#{id},title,short,high\n" }.join}")
    write(File.join(@dir, "report.csv"), "Name: Short title\nid\n#{IDS.join("\n")}\n")
    write(File.join(@dir, "map.json"), JSON.generate("Short title" => "title/short"))

    output, status = run_in(@dir, "uv", "run", "--quiet", "--locked", SCRIPT, "audit/issues.csv", "report.csv",
                            "--issue-map", "map.json", "--out", "out",
                            extra_env: { "UV_CACHE_DIR" => uv_cache })

    assert status.success?, output
    score = File.read(File.join(@dir, "out/score.md"))
    assert_includes score, "3 products audited"
    # google, script, both, script only, google only, precision, recall, not in audit
    assert_includes score, "| title/short | 3 | 3 | 3 | 0 | 0 | 1.0 | 1.0 | 0 |"
  end

  private

  # The sandbox HOME is empty; without the real cache every run would download pandas.
  def uv_cache
    Open3.capture2("uv", "cache", "dir").first.strip
  end
end
