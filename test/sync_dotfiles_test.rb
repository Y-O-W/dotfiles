# frozen_string_literal: true

require "test_helper"
require "sandbox"

# The command's use of lib/json_drift.rb; chezmoi is a stub.
class SyncDotfilesTest < Minitest::Test
  include Sandbox

  def test_reports_json_that_differs_only_in_key_order_apart_from_real_drift
    repo = File.join(File.realpath(@dir), "repo")
    %w[bin/sync-dotfiles lib/json_drift.rb].each do |path|
      FileUtils.mkdir_p(File.dirname(File.join(repo, path)))
      FileUtils.cp(File.join(ROOT, path), File.join(repo, path))
    end
    { "order.json" => ['{"a":1,"b":2}', '{"b":2,"a":1}'], "real.json" => ['{"a":1}', '{"a":2}'] }
      .each do |name, (source, live)|
        write(File.join(repo, "home", name), source)
        write(File.join(@home, name), live)
      end
    stub_tool "chezmoi", <<~SH
      case "$1 $2" in
        "source-path ") echo "#{repo}/home" ;;
        "source-path "*) echo "#{repo}/home/${2##*/}" ;;
        "execute-template "*) echo "#{@home}" ;;
        "status ") printf 'MM order.json\\nMM real.json\\n' ;;
      esac
    SH

    output, status = run_in(repo, File.join(repo, "bin/sync-dotfiles"))

    assert status.success?, output
    assert_includes output, "==> Drifted (1):\n  ~/real.json\n"
    assert_includes output, "Order-only drift ignored (1) -- equal as data, only the key order differs:\n  ~/order.json\n"
  end
end
