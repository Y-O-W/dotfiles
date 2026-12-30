# frozen_string_literal: true

require "test_helper"
require "spec_gate"

# Spec: openspec "agent-instructions".
class AgentInstructionsTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_it_names_the_commands
    ["`bundle install`", "`bundle exec rake`", "`bin/spec-gate check`"].each do |command|
      assert_includes agents, command
    end
  end

  def test_it_says_where_a_deployed_file_is_changed
    assert_includes flat(agents), "`home/` is the chezmoi source"
  end

  # The folder names come from the gate, so that the text can't fall behind it.
  def test_the_free_files_leave_out_every_guarded_folder
    assert_includes free_files, "a hidden folder"
    SpecGate::GUARDED_FOLDERS.each { |folder| assert_includes free_files, "`#{folder}/`" }
  end

  def test_it_forbids_pushing_to_main_and_merging_past_a_failing_check
    assert_includes flat(agents), "Never push to `main`"
    assert_includes flat(agents), "never merge past a failing check"
  end

  def test_it_holds_no_placeholder
    refute_includes agents, "TODO"
  end

  private

  def agents
    File.read(File.join(ROOT, "AGENTS.md"), encoding: "UTF-8")
  end

  def flat(text)
    text.gsub(/\s+/, " ")
  end

  # The bullet that lists what needs no plan.
  def free_files
    bullet = agents.split(/^(?=- |## )/).find { |part| part.include?("Free without one:") }
    refute_nil bullet, "AGENTS.md has no \"Free without one:\" statement"

    flat(bullet[/Free without one:.*/m])
  end
end
