# frozen_string_literal: true

require "test_helper"
require "spec_gate_repo"
require "rbconfig"

# Spec: openspec "spec-gate", pull requests cannot weaken their own check.
class SpecGatePullRequestTest < Minitest::Test
  include SpecGateRepo

  def test_a_head_that_adds_its_own_key_is_still_judged_by_the_base_keys
    trust make_key("owner")
    stranger = make_key("stranger")
    add SpecGate::SIGNERS, allowed_signer(stranger)
    plan
    approve stranger
    move PLAN, ARCHIVED
    change_code

    assert_equal ["lib/conventions.rb", SpecGate::SIGNERS], unapproved
  end

  def test_the_first_key_cannot_vouch_for_itself
    key = make_key("owner")
    add SpecGate::SIGNERS, allowed_signer(key)
    plan
    approve key
    move PLAN, ARCHIVED

    assert_equal [SpecGate::SIGNERS], unapproved
  end

  def test_a_head_that_rewrites_the_check_is_still_judged_by_the_base_code
    on_main do
      %w[bin/spec-gate lib/spec_gate.rb lib/spec_gate/approval.rb lib/spec_gate/signer.rb].each do |path|
        add path, File.read(File.join(ROOT, path))
      end
    end
    add "lib/spec_gate.rb", "module SpecGate\n  def self.run(*) = 0\nend\n"
    commit "Always pass"
    base_checkout = File.join(@dir, "base")
    git(@repo, "worktree", "add", "--quiet", base_checkout, "main")

    output, status = run_in(base_checkout, RbConfig.ruby, "bin/spec-gate", "check",
                            "--repo", @repo, "--base", "main", "--head", "change")

    assert_equal 1, status.exitstatus, output
    assert_includes output, "lib/spec_gate.rb"
  end
end
