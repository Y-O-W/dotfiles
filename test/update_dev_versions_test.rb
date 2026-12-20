# frozen_string_literal: true

require "test_helper"
require "sandbox"

# Spec: openspec "dev-version-updates".
class UpdateDevVersionsTest < Minitest::Test
  include Sandbox

  def setup
    super
    @repo = File.join(@dir, "repo")
    write(File.join(@repo, "home/dot_ruby-version"), "3.4.1\n")
    write(File.join(@repo, "home/dot_Brewfile"), "brew \"postgresql@17\"\n")
    write(File.join(@repo, "notes.txt"), "old\n")
    # The script finds the repository from its own location.
    FileUtils.mkdir_p(File.join(@repo, "bin"))
    FileUtils.cp(File.join(ROOT, "bin/update-dev-versions"), File.join(@repo, "bin"))
    git @repo, "init", "--quiet"
    git @repo, "add", "."
    git @repo, "commit", "--quiet", "-m", "start"

    stub_tool "rbenv", '[ "$2" = -l ] && echo 3.4.2 || true'
    stub_tool "brew", '[ "$1" = search ] && echo postgresql@17 || true'
    %w[gem chezmoi].each { |name| stub_tool name }
  end

  def test_commits_only_the_bumped_file
    write(File.join(@repo, "notes.txt"), "new\n")
    git @repo, "add", "notes.txt"

    output, status = run_in(@repo, File.join(@repo, "bin/update-dev-versions"))

    assert status.success?, output
    assert_equal "home/dot_ruby-version\n", git(@repo, "show", "--name-only", "--format=", "HEAD")
    assert_equal "notes.txt\n", git(@repo, "diff", "--cached", "--name-only")
  end
end
