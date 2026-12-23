# frozen_string_literal: true

require "test_helper"
require "conventions"
require "fileutils"
require "tmpdir"

# Spec: openspec "code-conventions".
class ConventionsTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)

  def test_allows_ruby
    assert_allowed "lib/report.rb", "# frozen_string_literal: true\n"
    assert_allowed "bin/report", "#!/usr/bin/env ruby\n"
    assert_allowed "app/views/show.html.erb", "<h1></h1>\n"
    assert_allowed "lib/tasks/db.rake", "task :seed\n"
  end

  def test_allows_shell
    assert_allowed "bin/deploy", "#!/usr/bin/env bash\n"
    assert_allowed "bin/hook", "#!/bin/sh\n"
    assert_allowed "lib/helpers.sh", "die() {\n"
    assert_allowed "home/prompt.zsh", "#!/usr/bin/env zsh\n"
    assert_allowed "home/.chezmoiscripts/run_once_10-x.sh.tmpl", "{{ if true -}}\n"
  end

  def test_allows_environment_files
    %w[README.md home/dot_zshrc home/dot_Brewfile home/dot_config/ghostty/config.ghostty
       home/dot_vim/plugin/stdheader.vim home/dot_config/starship.toml .github/workflows/ci.yml
       home/dot_gitconfig.tmpl home/agent.plist.tmpl openspec/changes/add-thing/approval.sig].each { |path| assert_allowed path, "x\n" }
  end

  def test_rejects_other_languages_by_extension
    %w[lib/report.py lib/app.js lib/app.ts lib/main.go lib/report.py.tmpl].each do |path|
      refute Conventions.allowed?(path, "x\n"), path
    end
  end

  def test_rejects_other_languages_by_shebang
    refute Conventions.allowed?("bin/report", "#!/usr/bin/env python3\n")
    refute Conventions.allowed?("bin/report", "#!/usr/bin/env -S node --no-warnings\n")
    refute Conventions.allowed?("lib/helpers.sh", "#!/usr/bin/perl\n")
  end

  def test_repository_only_has_allowed_files
    assert_empty Conventions.violations(ROOT), "write it in Ruby, or see #{Conventions::EXCEPTIONS_LIST}"
  end

  def test_lists_only_name_existing_files
    listed = Conventions.listed(ROOT, Conventions::GRANDFATHERED_LIST) +
             Conventions.listed(ROOT, Conventions::EXCEPTIONS_LIST)

    assert_empty(listed.reject { |path| File.file?(File.join(ROOT, path)) })
  end

  # CI installs gems into vendor/bundle inside the checkout.
  def test_installed_gems_are_not_checked
    assert system("git", "-C", ROOT, "check-ignore", "--quiet", "vendor/bundle/gems/x/ext/x.c")
  end

  def test_every_lib_file_has_a_test
    assert_empty Conventions.untested_libs(ROOT), "add test/<same path>_test.rb"
  end

  # Spec: openspec "shell-script-testing", which files are linted.
  def test_lists_sh_and_bash_scripts_and_libraries
    in_repository(
      "bin/tool" => "#!/usr/bin/env bash\n",
      "hooks/pre-push" => "#!/bin/sh\n",
      "lib/helpers.sh" => "die() {\n",
      "home/prompt.zsh" => "#!/usr/bin/env zsh\n",
      "bin/report" => "#!/usr/bin/env ruby\n",
      "home/run_once_x.sh.tmpl" => "#!/bin/bash\n",
      "README.md" => "# Read me\n"
    ) do |root|
      assert_equal %w[bin/tool hooks/pre-push lib/helpers.sh], Conventions.shell_scripts(root).sort
    end
  end

  private

  def in_repository(files)
    Dir.mktmpdir do |root|
      assert system("git", "-C", root, "init", "--quiet")
      files.each do |path, content|
        FileUtils.mkdir_p(File.dirname(File.join(root, path)))
        File.write(File.join(root, path), content)
      end
      yield root
    end
  end


  def assert_allowed(path, first_line)
    assert Conventions.allowed?(path, first_line), path
  end
end
