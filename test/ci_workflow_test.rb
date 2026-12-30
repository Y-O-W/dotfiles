# frozen_string_literal: true

require "test_helper"
require "conventions"
require "yaml"

# Spec: openspec "ci-dependency-cache".
class CiWorkflowTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  # This file holds the strings it searches for.
  SELF = "test/ci_workflow_test.rb"
  STEPS = YAML.safe_load_file(File.join(ROOT, ".github/workflows/ci.yml")).dig("jobs", "test", "steps")
  SETUP_UV = STEPS.find { |step| step["uses"].to_s.start_with?("astral-sh/setup-uv@") }
  PATTERNS = SETUP_UV.dig("with", "cache-dependency-glob").to_s.split

  def test_every_file_that_declares_dependencies_is_in_the_cache_key
    declaring = files.select { |path| path != SELF && declares_dependencies?(path, File.binread(File.join(ROOT, path))) }

    refute_empty declaring, "no file was recognised as declaring dependencies"
    assert_empty declaring.reject { |path| PATTERNS.any? { |pattern| matches?(pattern, path) } },
                 "add them to cache-dependency-glob in ci.yml"
  end

  def test_every_pattern_of_the_cache_key_matches_a_file
    refute_empty PATTERNS, "ci.yml sets no cache-dependency-glob"
    assert_empty PATTERNS.reject { |pattern| files.any? { |path| matches?(pattern, path) } },
                 "these patterns match no file"
  end

  private

  # A deleted file stays in the index until the deletion is staged.
  def files
    Conventions.repository_files(ROOT).select { |path| File.file?(File.join(ROOT, path)) }
  end

  def matches?(pattern, path)
    File.fnmatch?(pattern, path, File::FNM_PATHNAME)
  end

  def declares_dependencies?(path, source)
    return source.match?(%r{^# /// script$}) if path.end_with?(".py")
    return true if path.end_with?(".py.lock")

    path.start_with?("test/") && path.end_with?(".rb") && source.include?('"--with"')
  end
end
