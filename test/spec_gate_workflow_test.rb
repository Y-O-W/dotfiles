# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "yaml"

# Spec: openspec "spec-gate". The workflow is what keeps a pull request from judging itself.
class SpecGateWorkflowTest < Minitest::Test
  include Sandbox

  WORKFLOW = YAML.safe_load_file(File.expand_path("../.github/workflows/spec-gate.yml", __dir__))
  JOBS = WORKFLOW.fetch("jobs")
  STEPS = JOBS.values.flat_map { |job| job.fetch("steps") }
  BASE = "${{ github.event.pull_request.base.sha }}"
  # The commit of this file, also when another repository calls it.
  GATE_REPOSITORY = "${{ job.workflow_repository }}"
  GATE_SHA = "${{ job.workflow_sha }}"
  FETCH = "Fetch the pull request head as data"

  def test_runs_from_the_base_branch_or_when_called
    # YAML 1.1 reads the key "on" as true.
    assert_equal ["pull_request_target", "workflow_call"], WORKFLOW.fetch(true).keys
  end

  # The ruleset of dotfiles requires the check by this name.
  def test_has_one_job_named_spec_gate
    assert_equal ["spec-gate"], JOBS.keys
    refute JOBS.fetch("spec-gate").key?("name")
  end

  def test_may_only_read
    assert_equal({ "contents" => "read" }, WORKFLOW.fetch("permissions"))
    assert_empty(JOBS.values.filter_map { |job| job["permissions"] })
  end

  def test_checks_out_the_judged_base_and_the_gate_apart_and_keeps_no_credential
    checkouts = STEPS.select { |step| step["uses"].to_s.start_with?("actions/checkout@") }

    assert_equal [{ "path" => "judged", "ref" => BASE, "fetch-depth" => 0, "persist-credentials" => false },
                  { "path" => "gate", "repository" => GATE_REPOSITORY, "ref" => GATE_SHA,
                    "persist-credentials" => false }],
                 checkouts.map { |step| step["with"] }
  end

  def test_takes_ruby_from_the_gate
    setup_ruby = STEPS.find { |step| step["uses"].to_s.start_with?("ruby/setup-ruby@") }

    assert_equal "gate", setup_ruby.dig("with", "working-directory")
  end

  # An empty repository would check out the judged one as the gate.
  def test_the_first_step_stops_a_run_that_cannot_tell_its_commit
    step = STEPS.first
    assert_equal({ "GATE_REPOSITORY" => GATE_REPOSITORY, "GATE_SHA" => GATE_SHA }, step["env"])
    known = { "GATE_REPOSITORY" => "owner/repo", "GATE_SHA" => "0" * 40 }

    assert run_step(step, known).last.success?
    known.each_key do |name|
      refute run_step(step, known.merge(name => "")).last.success?, "passed with an empty #{name}"
    end
  end

  # A private repository refuses the fetch without the token, and no checkout stored it.
  def test_fetches_the_head_into_the_judged_repository_with_the_token
    fetch = STEPS.find { |step| step["name"] == FETCH }
    log = File.join(@dir, "git.log")
    stub_tool "git", %(printf '%s\\n' "$@" > "#{log}")

    output, status = run_step(fetch, { "NUMBER" => "7", "TOKEN" => "secret" })

    assert status.success?, output
    assert_equal "judged", fetch["working-directory"]
    assert_equal "${{ github.token }}", fetch.dig("env", "TOKEN")
    header = ["x-access-token:secret"].pack("m0")
    assert_equal ["-c", "http.https://github.com/.extraheader=AUTHORIZATION: basic #{header}",
                  "fetch", "origin", "refs/pull/7/head"],
                 File.readlines(log, chomp: true)
  end

  # The head is only fetched and compared, never checked out or installed from.
  def test_runs_nothing_of_the_judged_repository
    commands = STEPS.drop(1).filter_map { |step| step["run"] unless step["name"] == FETCH }

    assert_equal ['gate/bin/spec-gate check --repo judged --base "$BASE_SHA" --head "$HEAD_SHA"'],
                 commands.map(&:strip)
  end

  # A value from the pull request reaches the shell only as an environment variable.
  def test_puts_no_expression_into_a_command
    refute(STEPS.any? { |step| step["run"].to_s.include?("${{") })
  end

  private

  # Runs a step's script the way GitHub runs it by default.
  def run_step(step, values)
    run_in(@dir, "bash", "-e", "-c", step.fetch("run"), extra_env: values)
  end
end
