# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "json"

# Spec: openspec "skill-trigger-evals".
class RunEvalTest < Minitest::Test
  include Sandbox

  SCRIPTS = File.join(ROOT, "home/private_dot_claude/skills/skill-creator-plus/scripts")
  # The names chezmoi deploys them under.
  DEPLOYED = { "literal_run_eval.py" => "run_eval.py", "utils.py" => "utils.py",
               "empty___init__.py" => "__init__.py" }.freeze

  # Uses the first copy of the skill it finds, as Claude might use any of several identical ones.
  CLAUDE = <<~'SH'
    sleep 1
    for file in .claude/commands/*.md; do break; done
    name=${file##*/}
    printf '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Skill","input":{"skill":"%s"}}]}}\n' "${name%.md}"
  SH

  def test_every_parallel_query_counts_and_no_copy_is_left
    FileUtils.mkdir_p([File.join(@dir, ".claude"), File.join(@dir, "scripts")])
    DEPLOYED.each { |source, name| FileUtils.cp(File.join(SCRIPTS, source), File.join(@dir, "scripts", name)) }
    write(File.join(@dir, "demo/SKILL.md"), "---\nname: demo\ndescription: Does demo things.\n---\n")
    write(File.join(@dir, "evals.json"), JSON.generate([{ query: "do a demo", should_trigger: true }]))
    stub_tool "claude", CLAUDE

    output, status = run_in(@dir, "python3", "-m", "scripts.run_eval", "--eval-set", "evals.json",
                            "--skill-path", "demo", "--num-workers", "4", "--runs-per-query", "4")

    assert status.success?, output
    result = JSON.parse(output).dig("results", 0)
    assert_equal [4, 4], result.values_at("triggers", "runs")
    assert_empty Dir.glob(File.join(@dir, ".claude/commands/*"))
  end
end
