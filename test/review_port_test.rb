# frozen_string_literal: true

require "test_helper"
require "sandbox"
require "rbconfig"
require "timeout"

# Spec: openspec "eval-review-server".
class ReviewPortTest < Minitest::Test
  include Sandbox

  SCRIPT = File.join(ROOT, "home/private_dot_claude/skills/skill-creator-plus/eval-viewer/generate_review.py")
  LISTENER = 'server = TCPServer.new("127.0.0.1", 0); puts server.addr[1]; $stdout.flush; server.accept; sleep'
  CLIENT = 'TCPSocket.new("127.0.0.1", Integer(ARGV[0])); puts "connected"; $stdout.flush; sleep'
  KILL_PORT = "import runpy, sys; runpy.run_path(sys.argv[1])['_kill_port'](int(sys.argv[2]))"

  def test_stops_the_listener_but_not_a_connected_client
    listener = start(LISTENER)
    port = listener.gets.strip
    client = start(CLIENT, port)
    client.gets

    output, status = run_in(@dir, "python3", "-c", KILL_PORT, SCRIPT, port)

    assert status.success?, output
    Timeout.timeout(5) { Process.wait(listener.pid) }
    assert_nil Process.wait(client.pid, Process::WNOHANG), "the connected client was stopped"
  ensure
    [listener, client].compact.each { |child| stop(child) }
  end

  private

  def start(code, *args)
    IO.popen([RbConfig.ruby, "-rsocket", "-e", code, *args])
  end

  def stop(child)
    Process.kill(:KILL, child.pid)
  rescue Errno::ESRCH
    # already gone
  ensure
    begin
      child.close
    rescue Errno::ECHILD
      # already reaped by the test
    end
  end
end
