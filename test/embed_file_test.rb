# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "json"

# Records what embed_file returns per file type, so it can be restructured safely.
class EmbedFileTest < Minitest::Test
  include Sandbox

  SCRIPT = File.join(ROOT, "home/private_dot_claude/skills/skill-creator-plus/eval-viewer/generate_review.py")
  CALL = <<~PY
    import json, pathlib, runpy, sys
    embed = runpy.run_path(sys.argv[1])["embed_file"]
    print(json.dumps([embed(pathlib.Path(p)) for p in sys.argv[2:]]))
  PY
  READ_ERROR = "(Error reading file)"

  def test_each_file_type
    names = %w[a.txt a.png a.pdf a.xlsx a.bin]
    names.each { |name| write(File.join(@dir, name), "hi") }

    assert_equal [
      { "name" => "a.txt", "type" => "text", "content" => "hi" },
      { "name" => "a.png", "type" => "image", "mime" => "image/png", "data_uri" => "data:image/png;base64,aGk=" },
      { "name" => "a.pdf", "type" => "pdf", "data_uri" => "data:application/pdf;base64,aGk=" },
      { "name" => "a.xlsx", "type" => "xlsx", "data_b64" => "aGk=" },
      { "name" => "a.bin", "type" => "binary", "mime" => "application/octet-stream",
        "data_uri" => "data:application/octet-stream;base64,aGk=" }
    ], embed(names)
  end

  # A folder in place of a file can't be read.
  def test_read_errors
    names = %w[b.txt b.png b.pdf b.xlsx b.bin]
    names.each { |name| FileUtils.mkdir_p(File.join(@dir, name)) }

    text, *others = embed(names)

    assert_equal({ "name" => "b.txt", "type" => "text", "content" => READ_ERROR }, text)
    assert_equal names.drop(1).map { |name| { "name" => name, "type" => "error", "content" => READ_ERROR } }, others
  end

  private

  def embed(names)
    output, status = run_in(@dir, "python3", "-c", CALL, SCRIPT, *names)
    assert status.success?, output
    JSON.parse(output)
  end
end
