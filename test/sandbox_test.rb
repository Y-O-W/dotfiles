# frozen_string_literal: true

require "test_helper"
require "sandbox"

# Spec: openspec "shell-script-testing", the bash that runs the scripts.
class SandboxTest < Minitest::Test
  include Sandbox

  def test_links_the_system_bash_ahead_of_any_other
    link = File.join(@stubs, "bash")

    assert File.symlink?(link), "no bash in the stubs directory"
    assert_equal "/bin/bash", File.readlink(link)
  end

  # Started through env, as a script's shebang starts it.
  def test_scripts_get_bash_3_2_on_macos_and_a_newer_one_elsewhere
    output, status = run_in(@dir, "/usr/bin/env", "bash", "-c", 'echo "${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]}"')

    assert status.success?, output
    if RUBY_PLATFORM.include?("darwin")
      assert_equal "3.2", output.strip
    else
      assert_operator output.to_i, :>=, 4
    end
  end
end
