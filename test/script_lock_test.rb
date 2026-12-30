# frozen_string_literal: true

require "test_helper"
require "conventions"

# Spec: openspec "script-dependency-lock".
class ScriptLockTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_every_script_with_dependencies_has_a_lockfile
    refute_empty scripts, "no script was recognised as declaring dependencies"
    assert_empty scripts.reject { |script| files.include?("#{script}.lock") },
                 "lock them with `uv lock --script <script>`"
  end

  def test_a_library_is_locked_at_the_same_versions_in_every_lockfile
    locked = scripts.map { |script| "#{script}.lock" }.select { |lock| files.include?(lock) }
    refute_empty locked, "no script has a lockfile"

    libraries = locked.map { |lock| versions(lock) }
    refute libraries.any?(&:empty?), "no version was read from a lockfile: has uv changed its format?"
    differing = libraries.flat_map(&:keys).uniq.select do |name|
      libraries.filter_map { |found| found[name] }.uniq.size > 1
    end

    assert_empty differing, "lock the scripts again with `uv lock --script <script> --upgrade`"
  end

  private

  def files
    Conventions.repository_files(ROOT).select { |path| File.file?(File.join(ROOT, path)) }
  end

  def scripts
    files.select { |path| path.end_with?(".py") && File.binread(File.join(ROOT, path)).match?(%r{^# /// script$}) }
  end

  # A lockfile holds several versions of a library where they differ by Python version.
  def versions(lock)
    File.read(File.join(ROOT, lock))
        .scan(/^\[\[package\]\]\nname = "([^"]+)"\nversion = "([^"]+)"/)
        .group_by(&:first)
        .transform_values { |pairs| pairs.map(&:last).sort }
  end
end
