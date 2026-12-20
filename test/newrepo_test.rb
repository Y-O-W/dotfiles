# frozen_string_literal: true

require "test_helper"
require "sandbox"

# Spec: openspec "staged-file-checks", the secret check.
class NewrepoTest < Minitest::Test
  include Sandbox

  def test_refuses_a_secret_under_a_non_ascii_folder
    assert_refused "Schlüssel/server.p12"
  end

  def test_refuses_a_secret_with_a_quote_in_its_name
    assert_refused 'my"server.pem.p12'
  end

  private

  # The openspec stub runs inside the new repository, before `git add .`.
  def assert_refused(secret)
    stub_tool "gh"
    stub_tool "openspec", 'mkdir -p "$(dirname "$SECRET")" && echo key > "$SECRET"'
    template = File.join(@dir, "template.md")
    write(template, "```markdown\n# <repo>\n```\n")

    output, status = run_in(@dir, File.join(ROOT, "bin/newrepo"), "demo", "--private", "--local-only",
                            extra_env: { "SECRET" => secret, "NEWREPO_AGENTS_TEMPLATE" => template })

    refute status.success?, output
    assert_includes output, "  #{secret}\n"
    refute File.exist?(File.join(@dir, "demo")), "the half-built repository is removed"
  end
end
