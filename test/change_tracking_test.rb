# frozen_string_literal: true

require "test_helper"
require "yaml"

# Spec: openspec "change-tracking", the rules an agent is given.
class ChangeTrackingTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  LINES = ["Epic: #<number>", "Issue: #<number>"].freeze

  def test_agents_md_requires_an_epic_and_an_issue_named_in_the_proposal
    assert_includes_all agents, *LINES, "sub-issue"
  end

  def test_agents_md_requires_the_update_and_comment_before_merge
    assert_includes_all agents, "offering its pull request for merge", "correct the issue and epic",
                        "comment on both", "Closes #<number>"
  end

  def test_the_proposal_is_asked_for_both_lines
    assert_includes_all config.dig("rules", "proposal").join(" "), *LINES
  end

  def test_the_tasks_are_asked_for_the_follow_up
    assert_includes_all config.dig("rules", "tasks").join(" "), "Workflow follow-up", "issue", "epic", "comment"
  end

  def test_applying_and_archiving_are_guided_to_update_and_comment
    %w[apply archive].each do |operation|
      guidance = config.dig("operations", operation, "guidance").to_a.join(" ")

      assert_includes_all guidance, "issue", "epic", "comment", "Closes #<number>"
    end
  end

  def test_agents_md_requires_revising_the_open_sub_issues_after_a_build
    assert_includes_all agents, "open sub-issues", "without asking"
  end

  def test_archiving_is_guided_to_revise_the_open_sub_issues
    guidance = config.dig("operations", "archive", "guidance").to_a.join(" ")

    assert_includes_all guidance, "open sub-issues", "without asking", "close as not planned only after the merge",
                        "lists every sub-issue", "sign", "roadmap", "blocked-by", "new sub-issue"
  end

  private

  def agents
    File.read(File.join(ROOT, "AGENTS.md"), encoding: "UTF-8").gsub(/\s+/, " ")
  end

  def config
    YAML.safe_load_file(File.join(ROOT, "openspec/config.yaml"))
  end

  def assert_includes_all(text, *phrases)
    phrases.each { |phrase| assert_includes text, phrase }
  end
end
