# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "json"

# Spec: openspec "git-identity".
class GitIdentityTest < Minitest::Test
  include Sandbox

  TEMPLATES = %w[dot_gitconfig.tmpl dot_gitconfig-work.tmpl .chezmoiignore].freeze
  PERSONAL = "me@personal.example"
  WORK = "me@work.example"

  def test_repos_under_the_work_organization_use_the_work_email
    apply(workOrg: "acme", emailWork: WORK)

    assert_equal WORK, email_in("Developer/work/acme/app")
    assert_equal PERSONAL, email_in("Developer/personal/app")
  end

  def test_without_a_work_organization_no_work_identity_is_set_up
    apply(workOrg: "", emailWork: "")

    assert_equal PERSONAL, email_in("Developer/work/acme/app")
    refute_includes File.read(File.join(@dest, ".gitconfig")), "includeIf"
    refute_path_exists File.join(@dest, ".gitconfig-work")
  end

  private

  def apply(data)
    # Git compares real paths, and the temporary directory is behind a symlink on macOS.
    @dest = File.join(File.realpath(@dir), "dest")
    source = File.join(@dir, "source")
    FileUtils.mkdir_p([@dest, source])
    TEMPLATES.each { |name| FileUtils.cp(File.join(ROOT, "home", name), source) }
    config = File.join(@dir, "chezmoi.json")
    write(config, JSON.generate(data: data.merge(emailPersonal: PERSONAL)))
    output, status = run_in(@dir, "chezmoi", "--config", config, "--source", source, "--destination", @dest, "apply")
    assert status.success?, output
  end

  def email_in(path)
    repo = File.join(@dest, path)
    FileUtils.mkdir_p(repo)
    own = { "HOME" => @dest, "GIT_CONFIG_GLOBAL" => File.join(@dest, ".gitconfig") }
    output, status = run_in(repo, "git", "init", "-q", extra_env: own)
    assert status.success?, output
    output, status = run_in(repo, "git", "config", "user.email", extra_env: own)
    assert status.success?, output
    output.strip
  end
end
