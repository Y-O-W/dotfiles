# frozen_string_literal: true

require "test_helper"
require "sandbox"

# Spec: openspec "staged-file-checks", the shell lint.
class LintShellTest < Minitest::Test
  include Sandbox

  HOOK = File.join(ROOT, "home/dot_git-hooks/executable_lint-shell")
  CLEAN = "#!/usr/bin/env bash\necho ok\n"
  BROKEN = "#!/usr/bin/env bash\ncd /nowhere\n"

  def setup
    super
    @repo = File.join(@dir, "repo")
    FileUtils.mkdir_p(@repo)
    git @repo, "init", "--quiet"
  end

  def test_passes_a_clean_script
    output, status = lint("bin/prüfen" => CLEAN)

    assert status.success?, output
  end

  def test_blocks_a_broken_script_with_a_non_ascii_name
    output, status = lint("bin/prüfen" => BROKEN)

    refute status.success?, output
    assert_includes output, "shellcheck warnings in bin/prüfen"
  end

  def test_applies_the_naming_rule_to_a_name_with_a_quote
    output, status = lint('bin/a"b.sh' => CLEAN)

    refute status.success?, output
    assert_includes output, 'bin/a"b.sh: a command has no extension'
  end

  def test_blocks_a_script_renamed_and_broken_in_one_commit
    output, status = rename("bin/tool", "bin/renamed", append: "cd /nowhere\n")

    refute status.success?, output
    assert_includes output, "shellcheck warnings in bin/renamed"
  end

  def test_applies_the_naming_rule_to_the_new_name_of_a_renamed_script
    output, status = rename("bin/tool", "bin/tool.sh")

    refute status.success?, output
    assert_includes output, "bin/tool.sh: a command has no extension"
  end

  private

  # Commits a script, renames it and runs the hook on the staged rename.
  def rename(from, to, append: "")
    write(File.join(@repo, from), CLEAN + ("echo line\n" * 10), executable: true)
    git @repo, "add", "."
    git @repo, "commit", "--quiet", "-m", "start"
    git @repo, "mv", from, to
    File.write(File.join(@repo, to), append, mode: "a")
    git @repo, "add", "."
    run_in(@repo, "sh", HOOK)
  end

  def lint(files)
    files.each { |path, content| write(File.join(@repo, path), content, executable: true) }
    git @repo, "add", "."
    run_in(@repo, "sh", HOOK)
  end
end
