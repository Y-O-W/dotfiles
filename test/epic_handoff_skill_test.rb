# frozen_string_literal: true

require "test_helper"

# Spec: openspec "epic-handoff", when the change-to-github-epic skill is offered.
class EpicHandoffSkillTest < Minitest::Test
  SKILL = File.expand_path("../home/private_dot_claude/skills/change-to-github-epic/SKILL.md", __dir__)

  def test_openspec_work_is_handed_off_after_exploring
    %w[description when_to_use].each do |field|
      assert_match(/after exploring a user story/i, frontmatter(field), field)
    end
  end

  def test_openspec_work_is_not_handed_off_around_apply
    %w[description when_to_use].each do |field|
      refute_match(%r{openspec-apply-change|opsx:apply}, frontmatter(field), field)
    end
  end

  private

  def frontmatter(field)
    File.read(SKILL, encoding: "UTF-8")[/^#{field}: (.+)$/, 1].to_s
  end
end
