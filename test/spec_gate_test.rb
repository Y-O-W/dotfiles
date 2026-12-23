# frozen_string_literal: true

require "test_helper"
require "spec_gate_repo"
require "rbconfig"

# Spec: openspec "spec-gate".
class SpecGateTest < Minitest::Test
  include SpecGateRepo

  def test_a_code_change_needs_approval
    add "lib/conventions.rb", "changed\n"

    assert_needs_approval "lib/conventions.rb"
  end

  def test_documentation_is_exempt
    add "README.md"
    add "docs/README.md"
    add "LICENSE"

    assert_needs_approval
  end

  def test_agent_instructions_are_not_exempt
    paths = %w[
      AGENTS.md CLAUDE.md docs/AGENTS.md .claude/commands/ship.md .agents/notes.md
      skills/audit/SKILL.md skills/audit/README.md home/dot_zshrc home/README.md
    ]
    paths.each { |path| add path }

    assert_needs_approval(*paths)
  end

  # No rule names these, so a tool that appears tomorrow is covered too.
  def test_markdown_that_is_not_a_readme_is_not_exempt
    paths = %w[
      GEMINI.md CLAUDE.local.md agents.md docs/guide.md .github/copilot-instructions.md
      .cursor/rules/style.mdc .some-new-tool/README.md
    ]
    paths.each { |path| add path }

    assert_needs_approval(*paths)
  end

  def test_main_specs_are_not_exempt
    add "openspec/specs/spec-gate/spec.md"
    add "openspec/specs/README.md"

    assert_needs_approval "openspec/specs/spec-gate/spec.md", "openspec/specs/README.md"
  end

  def test_a_lockfile_is_not_exempt
    add "Gemfile.lock"

    assert_needs_approval "Gemfile.lock"
  end

  def test_a_symlink_is_not_exempt
    File.symlink("lib/conventions.rb", File.join(@repo, "README.md"))

    assert_needs_approval "README.md"
  end

  def test_removing_a_symlink_is_not_exempt
    File.symlink("lib/conventions.rb", File.join(@repo, "README.md"))
    commit "Add a link"
    git(@repo, "switch", "--quiet", "main")
    git(@repo, "merge", "--quiet", "change")
    git(@repo, "switch", "--quiet", "change")
    File.delete(File.join(@repo, "README.md"))

    assert_needs_approval "README.md"
  end

  def test_an_executable_is_not_exempt
    write(File.join(@repo, "README.md"), "#!/bin/sh\n", executable: true)

    assert_needs_approval "README.md"
  end

  def test_renaming_into_an_exempt_name_does_not_exempt
    git(@repo, "mv", "lib/conventions.rb", "README.md")

    assert_needs_approval "lib/conventions.rb"
  end

  def test_a_new_change_folder_and_waiver_files_are_exempt
    %w[
      openspec/changes/add-thing/.openspec.yaml openspec/changes/add-thing/proposal.md
      openspec/changes/add-thing/specs/thing/spec.md openspec/changes/add-thing/tasks.md
      openspec/waivers/abc openspec/waivers/abc.sig
    ].each { |path| add path }

    assert_needs_approval
  end

  def test_editing_an_archived_change_needs_approval
    on_main { add "#{ARCHIVED}/proposal.md" }
    add "#{ARCHIVED}/proposal.md", "reworded\n"

    assert_needs_approval "#{ARCHIVED}/proposal.md"
  end

  def test_deleting_an_archived_change_needs_approval
    on_main { add "#{ARCHIVED}/proposal.md" }
    File.delete(File.join(@repo, ARCHIVED, "proposal.md"))

    assert_needs_approval "#{ARCHIVED}/proposal.md"
  end

  def test_adding_a_file_to_an_archived_change_needs_approval
    on_main { add "#{ARCHIVED}/proposal.md" }
    add "#{ARCHIVED}/specs/thing/spec.md"

    assert_needs_approval "#{ARCHIVED}/specs/thing/spec.md"
  end

  def test_editing_or_deleting_a_waiver_on_the_base_needs_approval
    on_main do
      add "openspec/waivers/old"
      add "openspec/waivers/old.sig"
    end
    add "openspec/waivers/old", "reworded\n"
    File.delete(File.join(@repo, "openspec/waivers/old.sig"))

    assert_needs_approval "openspec/waivers/old", "openspec/waivers/old.sig"
  end

  # The second folder's name starts with the finished one's, and is still new.
  def test_new_archives_and_waivers_beside_finished_ones_are_exempt
    on_main do
      add "#{ARCHIVED}/proposal.md"
      add "openspec/waivers/old"
    end
    add "#{ARCHIVED}-too/proposal.md"
    add "openspec/changes/add-other/proposal.md"
    add "openspec/waivers/new"

    assert_needs_approval
  end

  def test_compares_with_the_merge_base
    add "README.md"
    commit "Document"
    git(@repo, "switch", "--quiet", "main")
    add "lib/other.rb"
    commit "Unrelated work on main"
    git(@repo, "switch", "--quiet", "change")

    assert_empty SpecGate.unapproved(@repo, base: "main", head: "change")
  end

  def test_fails_with_the_reason_when_the_base_cannot_be_read
    error = assert_raises(SpecGate::Error) do
      SpecGate.unapproved(@repo, base: "no-such-ref", head: "HEAD")
    end

    assert_includes error.message, "no-such-ref"
  end

  def test_the_command_exits_0_when_passing_1_when_failing_and_2_on_errors
    add "README.md"
    commit "Document"
    output, status = spec_gate("check", "--base", "main")
    assert_equal 0, status.exitstatus, output

    add "lib/conventions.rb", "changed\n"
    add "lib/new.rb"
    commit "Change code"
    output, status = spec_gate("check", "--base", "main")
    assert_equal 1, status.exitstatus, output
    assert_includes output, "lib/conventions.rb"
    assert_includes output, "lib/new.rb"

    [%w[check --base no-such-ref], %w[check --nonsense], %w[], %w[frobnicate]].each do |arguments|
      output, status = spec_gate(*arguments)
      assert_equal 2, status.exitstatus, output
    end
  end

  private

  def spec_gate(*arguments)
    command = File.join(ROOT, "bin/spec-gate")
    assert File.executable?(command), "bin/spec-gate is not executable"
    run_in(@repo, RbConfig.ruby, command, *arguments)
  end

  # Commits what the test changed, then compares the branch with main.
  def assert_needs_approval(*paths)
    commit "Change"

    assert_equal paths.sort, SpecGate.unapproved(@repo, base: "main", head: "HEAD").sort
  end
end
