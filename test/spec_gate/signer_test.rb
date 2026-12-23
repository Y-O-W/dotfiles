# frozen_string_literal: true

require "test_helper"
require "spec_gate_repo"
require "rbconfig"
require "socket"
require "stringio"

# Spec: openspec "spec-gate", signing needs the owner.
class SpecGateSignerTest < Minitest::Test
  include SpecGateRepo

  Input = Struct.new(:tty?)
  PASSPHRASE = "a test passphrase"
  SIGNATURE = "#{PLAN}/approval.sig".freeze

  def setup
    super
    @key = make_key("spec_approval", passphrase: PASSPHRASE)
    trust @key
    @askpass = File.join(@dir, "askpass")
    write @askpass, "#!/bin/sh\necho '#{PASSPHRASE}'\n", executable: true
    @agents = []
    @out = StringIO.new
  end

  def teardown
    @agents.each { |pid, socket| stop(pid, socket) }
    super
  end

  def test_an_approved_change_passes_with_its_implementation
    valid_change
    signer.approve("add-thing")
    move PLAN, ARCHIVED
    change_code

    assert_empty unapproved
  end

  def test_a_signature_survives_a_real_openspec_archive
    valid_change
    signer.approve("add-thing")
    add "#{PLAN}/tasks.md", "## 1. Thing\n\n- [x] 1.1 Add it\n"
    output, status = run_in(@repo, "openspec", "archive", "add-thing", "--yes",
                            extra_env: { "OPENSPEC_TELEMETRY" => "0" })
    assert status.success?, output
    change_code

    refute_path_exists File.join(@repo, PLAN)
    assert_path_exists File.join(@repo, "openspec/specs/thing/spec.md")
    assert_empty unapproved
  end

  def test_a_waived_diff_passes
    change_code
    commit "Fix"
    signer.waive("Fix a typo", base: "main")

    assert_empty unapproved
    assert_includes @out.string, "lib/conventions.rb"
  end

  def test_waiving_refuses_uncommitted_changes
    change_code

    assert_refused(/commit/) { signer.waive("Fix a typo", base: "main") }
    refute_path_exists File.join(@repo, "openspec/waivers")
  end

  def test_control_characters_cannot_hide_a_file_from_the_owner
    add "lib/\e[2Khidden.rb"
    commit "Sneak"
    signer.waive("Fix a typo", base: "main")

    refute_includes @out.string, "\e"
    assert_includes @out.string, "hidden.rb"
  end

  def test_refuses_without_a_terminal
    valid_change

    assert_refused(/terminal/) { signer(input: Input.new(false)).approve("add-thing") }
    refute_path_exists File.join(@repo, SIGNATURE)
  end

  def test_the_command_refuses_without_a_terminal
    valid_change
    command = File.join(ROOT, "bin/spec-gate")
    output, status = run_in(@repo, RbConfig.ruby, command, "approve", "add-thing")

    assert_equal 2, status.exitstatus, output
    assert_includes output, "terminal"
    refute_path_exists File.join(@repo, SIGNATURE)
  end

  def test_refuses_a_key_without_a_passphrase
    valid_change

    assert_refused(/no passphrase/) { signer(key: make_key("open")).approve("add-thing") }
  end

  def test_refuses_a_key_the_session_agent_holds
    valid_change

    assert_refused(/holds the approval key/) { signer(sockets: [agent(@key)]).approve("add-thing") }
  end

  def test_refuses_a_key_the_other_agent_holds
    valid_change
    sockets = [agent, agent(@key)]

    assert_refused(/holds the approval key/) { signer(sockets:).approve("add-thing") }
  end

  def test_is_not_fooled_by_a_rewritten_public_key_file
    valid_change
    socket = agent(@key)
    File.write("#{@key}.pub", File.read("#{make_key("decoy")}.pub"))

    assert_refused(/holds the approval key/) { signer(sockets: [socket]).approve("add-thing") }
  end

  def test_refuses_when_an_agent_cannot_be_asked
    valid_change
    socket = File.join(@dir, "dead.sock")
    UNIXServer.new(socket).close

    assert_refused(/cannot ask/) { signer(sockets: [socket]).approve("add-thing") }
  end

  def test_signs_when_no_agent_is_set_up
    valid_change
    signer(sockets: [nil, File.join(@dir, "missing.sock")]).approve("add-thing")

    assert_path_exists File.join(@repo, SIGNATURE)
  end

  def test_asks_the_session_agent_and_1password
    sockets = SpecGate::Signer.default_sockets("SSH_AUTH_SOCK" => "/s.sock", "HOME" => "/h")

    assert_equal ["/s.sock", "/h/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"], sockets
  end

  def test_refuses_a_change_that_fails_strict_validation
    add "#{PLAN}/proposal.md", "Nothing else.\n"

    assert_refused(/strict validation/) { signer.approve("add-thing") }
    refute_path_exists File.join(@repo, SIGNATURE)
  end

  def test_refuses_a_change_that_names_no_issue
    valid_change(issue: "")

    assert_refused(/names no issue/) { signer.approve("add-thing") }
    refute_path_exists File.join(@repo, SIGNATURE)
  end

  def test_refuses_a_name_an_archived_change_has
    valid_change
    add "#{ARCHIVED}/proposal.md"

    assert_refused(/already archived/) { signer.approve("add-thing") }
    refute_path_exists File.join(@repo, SIGNATURE)
  end

  def test_refuses_a_name_that_is_not_a_change
    ["no-such-change", "archive", "../..", "--all"].each do |name|
      assert_refused(/no change/) { signer.approve(name) }
    end
  end

  private

  def signer(key: @key, sockets: [], input: Input.new(true))
    env = { "SSH_ASKPASS" => @askpass, "SSH_ASKPASS_REQUIRE" => "force", "OPENSPEC_TELEMETRY" => "0" }
    SpecGate::Signer.new(@repo, key:, sockets:, input:, out: @out, env:)
  end

  def assert_refused(reason, &block)
    error = assert_raises(SpecGate::Signer::Refused, &block)
    assert_match reason, error.message
  end

  # A throwaway ssh-agent, holding the key if one is given. Returns its socket.
  def agent(key = nil)
    socket = File.join(@dir, "agent#{@agents.size}.sock")
    output, status = run_in(@dir, "ssh-agent", "-s", "-a", socket)
    assert status.success?, output
    @agents << [Integer(output[/SSH_AGENT_PID=(\d+)/, 1]), socket]
    if key
      env = { "SSH_AUTH_SOCK" => socket, "SSH_ASKPASS" => @askpass, "SSH_ASKPASS_REQUIRE" => "force" }
      output, status = run_in(@dir, "ssh-add", key, extra_env: env)
      assert status.success?, output
    end
    socket
  end

  # A stopping agent removes its socket, which must happen before the folder is removed.
  def stop(pid, socket)
    Process.kill("TERM", pid)
    200.times do
      break unless File.exist?(socket)

      sleep 0.01
    end
  end

  def valid_change(issue: "Issue: #12")
    add "#{PLAN}/proposal.md", "#{issue}\n\n## Why\n\nA test needs a change that passes strict validation.\n\n" \
                               "## What Changes\n\n- Add a thing.\n"
    add "#{PLAN}/tasks.md", "## 1. Thing\n\n- [ ] 1.1 Add it\n"
    add "#{PLAN}/specs/thing/spec.md", "## ADDED Requirements\n\n### Requirement: A thing exists\n" \
                                       "The system SHALL have a thing.\n\n#### Scenario: Looking\n" \
                                       "- **WHEN** someone looks\n- **THEN** the thing is there\n"
  end
end
