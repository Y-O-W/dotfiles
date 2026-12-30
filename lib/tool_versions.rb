# frozen_string_literal: true

require "open3"
require "yaml"

# The exact versions of the runtimes and check tools CI runs. Spec: openspec "ci-tool-versions".
module ToolVersions
  # Where the `env` block of the test job names each pin. Ruby's is .ruby-version.
  CI_ENV = {
    "python" => "PYTHON_PIN", "node" => "NODE_PIN", "uv" => "UV_PIN", "shellcheck" => "SHELLCHECK_PIN"
  }.freeze
  COMMANDS = {
    "ruby" => "ruby", "python" => "python3", "node" => "node", "uv" => "uv", "shellcheck" => "shellcheck"
  }.freeze

  module_function

  def pins(root)
    env = YAML.safe_load_file(File.join(root, ".github/workflows/ci.yml")).dig("jobs", "test", "env").to_h
    ruby = File.read(File.join(root, ".ruby-version")).strip
    { "ruby" => ruby }.merge(CI_ENV.transform_values { |key| env[key]&.to_s })
  end

  # The names whose pin would let a new release in.
  def inexact(pins)
    pins.reject { |_, version| exact?(version) }.keys
  end

  # Whether a pin names one release. The version is a String, or nil where no pin is set.
  # Three bare numbers and nothing else, because that is what `installed` reads from a tool:
  # a "v" prefix or a prerelease suffix could never match it.
  def exact?(version)
    version.to_s.match?(/\A\d+\.\d+\.\d+\z/)
  end

  # One line per tool that is not at its pin. Only CI must match: a developer's machine floats.
  def differences(pins, env: ENV, installed: method(:installed))
    return [] unless env["CI"]

    pins.filter_map do |name, pin|
      found = installed.call(name)
      "#{name}: pinned #{pin}, found #{found || "none"}" unless found == pin
    end
  end

  def installed(name)
    output, = Open3.capture2e(COMMANDS.fetch(name), "--version")
    output[/\d+\.\d+\.\d+/]
  rescue Errno::ENOENT
    nil
  end
end
