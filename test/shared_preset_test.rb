# frozen_string_literal: true

require "test_helper"
require "shared_rules"

# Spec: openspec "shared-preset".
class SharedPresetTest < Minitest::Test
  include SharedRules

  PRESET = "presets/spec-gate.yaml"

  def test_a_new_change_records_the_preset
    assert_equal "spec-gate", shared_rules.dig(:change, "preset")
  end

  def test_the_shared_rules_come_before_those_of_dotfiles
    { proposal: %w[rules proposal], tasks: %w[rules tasks],
      apply: %w[operations apply guidance], archive: %w[operations archive guidance] }.each do |key, path|
      shared = preset.dig(*path).to_a

      refute_empty shared, "the preset has no #{path.join('.')}"
      assert_equal shared + config.dig(*path).to_a, shared_rules.fetch(key)
    end
  end

  def test_dotfiles_repeats_no_shared_rule
    assert_empty config.dig("rules", "tasks").to_a & preset.dig("rules", "tasks").to_a
    assert_nil config.dig("rules", "proposal")
    assert_nil config["operations"]
  end

  def test_asks_for_the_failing_test_first_where_there_is_behaviour_to_test
    assert_includes preset.dig("rules", "tasks").to_a,
                    "Where the change has behaviour to test, put each failing test before the task that implements it"
  end

  def test_dotfiles_names_its_test_tool_and_its_check
    own = config.dig("rules", "tasks").to_a.join(" ")

    assert_includes own, "Minitest"
    assert_includes own, "bundle exec rake"
  end

  private

  def preset
    path = File.join(ROOT, PRESET)
    assert File.file?(path), "#{PRESET} is missing"
    YAML.safe_load_file(path)
  end

  def config
    YAML.safe_load_file(File.join(ROOT, "openspec/config.yaml"))
  end
end
