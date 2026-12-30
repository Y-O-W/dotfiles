# frozen_string_literal: true

require "json"
require "sandbox"
require "yaml"

# What OpenSpec gives an agent for a new change, with this repository's preset and config.
module SharedRules
  include Sandbox

  # OpenSpec is slow to start, so it is asked once for all tests.
  CACHE = {}

  private

  def shared_rules
    CACHE[:rules] ||= ask_openspec
  end

  def ask_openspec
    project = File.join(@dir, "project")
    FileUtils.mkdir_p(%w[openspec/specs openspec/changes/archive].map { |folder| File.join(project, folder) })
    presets = File.join(ROOT, "presets")
    FileUtils.cp_r(presets, project) if File.directory?(presets)
    FileUtils.cp(File.join(ROOT, "openspec/config.yaml"), File.join(project, "openspec"))
    openspec(project, "new", "change", "trial")

    { change: YAML.safe_load_file(File.join(project, "openspec/changes/trial/.openspec.yaml"), permitted_classes: [Date]),
      proposal: instructions(project, "proposal")["rules"].to_a,
      tasks: instructions(project, "tasks")["rules"].to_a,
      apply: instructions(project, "apply")["operationGuidance"].to_a,
      archive: instructions(project, "archive")["operationGuidance"].to_a }
  end

  def instructions(project, subject)
    JSON.parse(openspec(project, "instructions", subject, "--change", "trial", "--json"))
  end

  def openspec(dir, *args)
    out, err, status = Open3.capture3(env.merge("OPENSPEC_TELEMETRY" => "0"), "openspec", *args,
                                      chdir: dir, unsetenv_others: true)
    assert status.success?, "openspec #{args.join(' ')}: #{err}#{out}"
    out
  end
end
