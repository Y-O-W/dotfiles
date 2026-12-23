# frozen_string_literal: true

require "test_helper"
require "spec_gate_repo"

# Spec: openspec "spec-gate", signed plans, main specs and waivers.
class SpecGateApprovalTest < Minitest::Test
  include SpecGateRepo

  CODE = ["lib/conventions.rb"].freeze
  SPEC = "openspec/specs/thing/spec.md"

  def setup
    super
    @key = make_key("owner")
    trust @key
  end

  def test_a_signed_archived_plan_covers_its_implementation
    signed_plan
    archive
    change_code

    assert_empty unapproved
  end

  def test_a_signed_plan_that_is_not_archived_covers_nothing
    signed_plan
    change_code

    assert_equal CODE, unapproved
  end

  def test_a_change_waiting_on_main_cannot_be_used_by_ticking_a_task
    on_main { signed_plan }
    add "#{PLAN}/tasks.md", "- [x] 1.1 Add it\n"
    change_code

    assert_equal CODE, unapproved
  end

  def test_an_unsigned_plan_covers_nothing
    plan
    archive
    change_code

    assert_equal CODE, unapproved
  end

  def test_a_key_main_does_not_allow_covers_nothing
    signed_plan make_key("stranger")
    archive
    change_code

    assert_equal CODE, unapproved
  end

  def test_a_plan_may_name_an_issue_in_another_repository
    plan(issue: "Issue: Y-O-W/dotfiles#12")
    approve @key
    archive
    change_code

    assert_empty unapproved
  end

  def test_the_issue_line_may_end_in_spaces_or_a_windows_line_ending
    ["Issue: #12  ", "Issue: #12\r", "Epic: #3\r\nIssue: #12\r"].each do |line|
      assert SpecGate::Approval.names_issue?("#{line}\n\nAdd a thing.\n".b), line.inspect
    end
  end

  def test_a_signed_plan_without_an_issue_covers_nothing
    ["", "Epic: #12", "Issue: #", "Issue: TBD", "Issue: 12", "See Issue: #12 first", "Issue: #12 and #13"].each do |line|
      plan(issue: line)
      approve @key
      archive
      change_code

      assert_equal CODE, unapproved, line.inspect
      git(@repo, "reset", "--quiet", "--hard", "main")
    end
  end

  def test_ticking_tasks_keeps_the_signature
    signed_plan
    add "#{PLAN}/tasks.md", "- [x] 1.1 Add it\n"
    archive
    change_code

    assert_empty unapproved
  end

  def test_any_other_edit_of_the_plan_breaks_the_signature
    { "proposal.md" => "Issue: #12\n\nAdd two things.\n", "tasks.md" => "- [x] 1.1 Add them\n",
      "design.md" => "Added later.\n" }.each do |file, content|
      signed_plan
      add "#{PLAN}/#{file}", content
      archive
      change_code

      assert_equal CODE, unapproved, file
      git(@repo, "reset", "--quiet", "--hard", "main")
    end
  end

  def test_a_plan_holding_a_symlink_covers_nothing
    plan
    File.symlink("proposal.md", File.join(@repo, PLAN, "link.md"))
    approve @key
    archive
    change_code

    assert_equal CODE + ["#{ARCHIVED}/link.md"], unapproved
  end

  def test_a_finished_changes_signature_cannot_be_reused
    on_main do
      signed_plan
      archive
    end

    %w[add-thing add-other].each do |name|
      FileUtils.cp_r(File.join(@repo, ARCHIVED), File.join(@repo, "openspec/changes/archive/2026-12-23-#{name}"))
      change_code

      assert_equal CODE, unapproved, name
      git(@repo, "reset", "--quiet", "--hard", "main")
    end
  end

  def test_a_finished_change_edited_since_still_covers_nothing
    on_main do
      signed_plan
      archive
    end
    signed = File.join(@dir, "signed")
    FileUtils.cp_r(File.join(@repo, ARCHIVED), signed)
    on_main { add "#{ARCHIVED}/proposal.md", "Add a thing, reworded.\n" }
    FileUtils.cp_r(signed, File.join(@repo, "openspec/changes/archive/2026-12-23-add-thing"))
    change_code

    assert_equal CODE, unapproved
  end

  def test_a_finished_changes_name_is_not_used_again
    on_main { plan(ARCHIVED) }
    plan
    add "#{PLAN}/proposal.md", "Issue: #12\n\nAdd another thing.\n"
    approve @key
    move PLAN, "openspec/changes/archive/2026-12-23-add-thing"
    change_code

    assert_equal CODE, unapproved
  end

  def test_an_archived_change_the_diff_does_not_touch_covers_nothing
    on_main do
      signed_plan
      archive
    end
    change_code

    assert_equal CODE, unapproved
  end

  def test_a_hand_edited_spec_fails_even_beside_a_signed_change
    signed_plan
    archive
    change_code
    add "openspec/specs/other/spec.md"

    assert_equal ["openspec/specs/other/spec.md"], unapproved
  end

  def test_an_archive_may_update_the_spec_it_has_a_delta_for
    signed_plan
    archive
    add SPEC

    assert_empty unapproved
  end

  def test_a_small_fix_with_a_waiver_passes
    change_code
    add SPEC
    waive

    assert_empty unapproved
  end

  def test_a_waiver_stops_counting_when_the_diff_changes
    change_code
    waive
    add "lib/conventions.rb", "changed again\n"

    assert_equal CODE, unapproved
  end

  def test_a_waiver_stops_counting_when_only_a_mode_changes
    change_code
    waive
    File.chmod(0o755, File.join(@repo, CODE.first))

    assert_equal CODE, unapproved
  end

  def test_unrelated_work_on_main_keeps_a_waiver_valid
    change_code
    waive
    commit "Fix"
    on_main { add "lib/other.rb" }

    assert_empty unapproved
  end

  def test_a_waiver_already_on_main_is_not_reused
    change_code
    message = waiver_message
    signed = signature(@key, message)
    on_main do
      add "openspec/waivers/old", message
      add "openspec/waivers/old.sig", signed
    end

    assert_equal CODE, unapproved

    add "openspec/waivers/copy", message
    add "openspec/waivers/copy.sig", signed

    assert_equal CODE, unapproved
  end

  def test_a_waiver_needs_a_signature_from_an_allowed_key
    change_code
    waive make_key("stranger")

    assert_equal CODE, unapproved

    File.delete(File.join(@repo, "openspec/waivers/fix.sig"))

    assert_equal CODE, unapproved
  end

  def test_a_signed_waiver_may_cover_a_waiver_deletion
    on_main { add "openspec/waivers/old" }
    File.delete(File.join(@repo, "openspec/waivers/old"))
    waive

    assert_empty unapproved
  end

  def test_a_waiver_for_one_waiver_deletion_does_not_cover_another
    on_main do
      add "openspec/waivers/old"
      add "openspec/waivers/other"
    end
    File.delete(File.join(@repo, "openspec/waivers/old"))
    message = waiver_message
    git(@repo, "reset", "--quiet", "--hard", "main")

    File.delete(File.join(@repo, "openspec/waivers/other"))
    add "openspec/waivers/fix", message
    add "openspec/waivers/fix.sig", signature(@key, message)

    assert_equal ["openspec/waivers/other"], unapproved
  end

  def test_openspec_still_validates_with_a_waiver_in_place
    add SPEC, <<~SPEC_TEXT
      # thing Specification

      ## Purpose

      Says what a thing does, for a test that needs one spec that passes strict validation.

      ## Requirements

      ### Requirement: A thing exists
      The system SHALL have a thing.

      #### Scenario: Looking
      - **WHEN** someone looks
      - **THEN** the thing is there
    SPEC_TEXT
    change_code
    waive
    output, status = run_in(@repo, "openspec", "validate", "--all", "--strict", "--no-interactive",
                            extra_env: { "OPENSPEC_TELEMETRY" => "0" })

    assert status.success?, output
    assert_includes output, "1 passed"
  end

  private

  def signed_plan(key = @key)
    plan
    approve key
  end

  def archive
    move PLAN, ARCHIVED
  end

  def waiver_message
    commit "Fix"
    changed = SpecGate.changed_files(@repo, base: "main", head: "HEAD")
    SpecGate::Approval.waiver_message("Fix a typo", SpecGate::Approval.diff_fingerprint(changed), "2026-12-23T10:00:00Z")
  end

  # Commits what is pending, then adds what "spec-gate waive" would.
  def waive(key = @key)
    message = waiver_message
    add "openspec/waivers/fix", message
    add "openspec/waivers/fix.sig", signature(key, message)
  end
end
