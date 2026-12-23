# frozen_string_literal: true

require "test_helper"
require "yaml"

# Spec: openspec "spec-gate". The workflow is what keeps a pull request from judging itself.
class SpecGateWorkflowTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../.github/workflows/spec-gate.yml", __dir__))
  STEPS = WORKFLOW.fetch("jobs").values.flat_map { |job| job.fetch("steps") }
  BASE = "${{ github.event.pull_request.base.sha }}"

  def test_runs_the_workflow_as_it_is_on_the_base_branch
    # YAML 1.1 reads the key "on" as true.
    assert_equal ["pull_request_target"], WORKFLOW.fetch(true).keys
  end

  def test_may_only_read
    assert_equal({ "contents" => "read" }, WORKFLOW.fetch("permissions"))
    assert_empty(WORKFLOW.fetch("jobs").values.filter_map { |job| job["permissions"] })
  end

  def test_checks_out_the_base_and_keeps_no_credential
    checkouts = STEPS.select { |step| step["uses"].to_s.start_with?("actions/checkout@") }

    assert_equal 1, checkouts.size
    assert_equal BASE, checkouts.first.dig("with", "ref")
    assert_equal false, checkouts.first.dig("with", "persist-credentials")
  end

  # The head is only fetched and compared, never checked out or installed from.
  def test_takes_the_head_as_data
    commands = STEPS.filter_map { |step| step["run"] }

    assert_equal ['git fetch origin "refs/pull/$NUMBER/head"',
                  'bin/spec-gate check --base "$BASE_SHA" --head "$HEAD_SHA"'], commands.map(&:strip)
  end

  # A value from the pull request reaches the shell only as an environment variable.
  def test_puts_no_expression_into_a_command
    refute(STEPS.any? { |step| step["run"].to_s.include?("${{") })
  end
end
