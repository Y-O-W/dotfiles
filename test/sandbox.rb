# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"

# Runs the repository's scripts in a temporary directory with its own HOME, git
# config and stub tools, so a test never touches the machine.
module Sandbox
  ROOT = File.expand_path("..", __dir__)

  def setup
    @dir = Dir.mktmpdir
    @home = File.join(@dir, "home")
    @stubs = File.join(@dir, "stubs")
    FileUtils.mkdir_p([@home, @stubs])
    # `#!/usr/bin/env bash` takes the first bash on PATH: pin the system's, 3.2 on macOS.
    File.symlink("/bin/bash", File.join(@stubs, "bash"))
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  private

  def env
    {
      "HOME" => @home, "PATH" => "#{@stubs}:#{ENV.fetch("PATH")}",
      "GIT_CONFIG_GLOBAL" => File::NULL, "GIT_CONFIG_NOSYSTEM" => "1",
      "GIT_AUTHOR_NAME" => "Test", "GIT_AUTHOR_EMAIL" => "test@example.com",
      "GIT_COMMITTER_NAME" => "Test", "GIT_COMMITTER_EMAIL" => "test@example.com"
    }
  end

  # Returns [stdout and stderr, status].
  def run_in(dir, *command, extra_env: {})
    Open3.capture2e(env.merge(extra_env), *command, chdir: dir, unsetenv_others: true)
  end

  def git(dir, *args)
    output, status = run_in(dir, "git", *args)
    assert status.success?, output
    output
  end

  def write(path, content, executable: false)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
    File.chmod(0o755, path) if executable
  end

  def stub_tool(name, body = "")
    write(File.join(@stubs, name), "#!/bin/sh\n#{body}\n", executable: true)
  end
end
