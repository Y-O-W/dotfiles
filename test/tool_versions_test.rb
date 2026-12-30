# frozen_string_literal: true

require "test_helper"
require "tool_versions"

# Spec: openspec "ci-tool-versions".
class ToolVersionsTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  PINS = { "node" => "26.15.1", "uv" => "0.14.0" }.freeze
  ON_CI = { "CI" => "true" }.freeze

  def test_every_pin_is_an_exact_version
    pins = ToolVersions.pins(ROOT)

    assert_equal %w[ruby python node uv shellcheck], pins.keys
    assert_empty ToolVersions.inexact(pins), "name an exact version in ci.yml or .ruby-version"
  end

  def test_a_version_line_is_rejected_by_name
    assert_equal %w[node python], ToolVersions.inexact(PINS.merge("node" => "26", "python" => "3.14"))
  end

  def test_a_range_a_wildcard_or_a_missing_pin_is_not_exact
    ["^2", "3.14.x", nil].each { |version| refute ToolVersions.exact?(version), version.inspect }
  end

  def test_another_version_is_reported_with_the_tool_the_pin_and_what_was_found
    found = PINS.merge("uv" => "0.15.0")

    assert_equal ["uv: pinned 0.14.0, found 0.15.0"],
                 ToolVersions.differences(PINS, env: ON_CI, installed: found.method(:[]))
  end

  def test_a_missing_tool_is_reported
    assert_equal ["uv: pinned 0.14.0, found none"],
                 ToolVersions.differences(PINS.slice("uv"), env: ON_CI, installed: ->(_) {})
  end

  def test_nothing_is_compared_outside_ci
    assert_empty ToolVersions.differences(PINS, env: {}, installed: ->(_) { flunk "compared outside CI" })
  end

  def test_the_version_is_read_from_the_tool_itself
    assert_equal RUBY_VERSION, ToolVersions.installed("ruby")
  end

  def test_the_tools_ci_runs_are_the_pinned_ones
    assert_empty ToolVersions.differences(ToolVersions.pins(ROOT))
  end
end
