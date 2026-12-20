# frozen_string_literal: true

require "test_helper"
require "conventions"
require "open3"

# Spec: openspec "shell-script-testing", every script is linted. The options are lint-shell's.
class ShellLintTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_every_shell_script_passes_shellcheck
    scripts = Conventions.shell_scripts(ROOT)
    refute_empty scripts

    # One run per script, so the failure names the file.
    failures = scripts.filter_map do |path|
      output, status = Open3.capture2e("shellcheck", "--severity=warning", "--external-sources", path, chdir: ROOT)
      "#{path}\n#{output}" unless status.success?
    end

    assert_empty failures, failures.join("\n")
  end
end
