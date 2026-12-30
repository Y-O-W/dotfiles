# frozen_string_literal: true

require "test_helper"

# Spec: openspec "codex-setup" and "uv-setup".
class BrewfileTest < Minitest::Test
  BREWFILE = File.expand_path("../home/dot_Brewfile", __dir__)

  def test_the_brewfile_restores_the_codex_cli
    assert_includes entries, %(cask "codex")
  end

  def test_the_brewfile_restores_the_codex_extension
    assert_includes entries, %(vscode "openai.chatgpt")
  end

  def test_the_brewfile_installs_uv
    assert_includes entries, %(brew "uv")
  end

  private

  def entries
    File.readlines(BREWFILE, chomp: true)
  end
end
