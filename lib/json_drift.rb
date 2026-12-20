# frozen_string_literal: true

require "json"

# The JSON side of bin/sync-dotfiles: apps rewrite their settings files in their own key order.
module JsonDrift
  # Kept on the machine only, see home/private_dot_claude/modify_settings.json.
  LOCAL_ONLY_KEYS = ["autoMode"].freeze

  module_function

  # Equal as data. Anything unreadable or unparseable counts as different, so it gets reported.
  def same?(source, target)
    read(source) == read(target)
  rescue SystemCallError, JSON::ParserError, EncodingError
    false
  end

  # Writes the live file, minus its local-only keys, over the tracked base. Keys keep the base's
  # order, so the git diff shows only real changes.
  def merge(base_path, live_path)
    live = read(live_path).except(*LOCAL_ONLY_KEYS)
    merged = align(live, read(base_path))
    File.write(base_path, "#{JSON.pretty_generate(merged)}\n", encoding: "UTF-8")
  end

  def read(path)
    JSON.parse(File.read(path, encoding: "UTF-8"))
  end

  # The content of live, keys in base order first and new keys after.
  def align(live, base)
    return live unless live.is_a?(Hash) && base.is_a?(Hash)

    known = base.keys.select { |key| live.key?(key) }
    known.to_h { |key| [key, align(live[key], base[key])] }.merge(live) { |_key, aligned, _raw| aligned }
  end
end
