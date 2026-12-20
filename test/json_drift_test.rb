# frozen_string_literal: true

require "test_helper"
require "json_drift"
require "tmpdir"

class JsonDriftTest < Minitest::Test
  TRACKED_BASE = File.expand_path("../home/.chezmoitemplates/claude-settings.json", __dir__)

  def setup
    @dir = Dir.mktmpdir
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  def test_same_ignores_key_order_and_whitespace
    assert JsonDrift.same?(file("a", '{"a":1,"b":[1,2]}'), file("b", "{ \"b\": [1, 2],\n \"a\": 1 }"))
  end

  def test_different_data_or_unreadable_files_are_not_the_same
    one = file("a", '{"a":[1,2]}')

    refute JsonDrift.same?(one, file("b", '{"a":[2,1]}'))
    refute JsonDrift.same?(one, file("c", "not json"))
    refute JsonDrift.same?(one, File.join(@dir, "missing"))
  end

  def test_merge_keeps_the_base_order_adds_new_keys_last_and_drops_auto_mode
    base = file("base", '{"b":{"y":1,"x":2},"a":1,"gone":0}')
    live = file("live", '{"new":"ü/","autoMode":{},"a":3,"b":{"x":2,"z":[],"y":1}}')

    JsonDrift.merge(base, live)

    expected = <<~JSON
      {
        "b": {
          "y": 1,
          "x": 2,
          "z": []
        },
        "a": 3,
        "new": "ü/"
      }
    JSON
    assert_equal expected, File.read(base, encoding: "UTF-8")
  end

  def test_merging_the_tracked_base_into_itself_changes_no_byte
    base = file("base", File.binread(TRACKED_BASE))

    JsonDrift.merge(base, TRACKED_BASE)

    assert_equal File.binread(TRACKED_BASE), File.binread(base)
  end

  private

  def file(name, content)
    File.join(@dir, name).tap { |path| File.binwrite(path, content) }
  end
end
