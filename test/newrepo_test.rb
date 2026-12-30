# frozen_string_literal: true

require "test_helper"
require "json"
require "sandbox"
require "spec_gate"

# Specs: openspec "new-repo", and "staged-file-checks" for the secret check.
class NewrepoTest < Minitest::Test
  include Sandbox

  SHA = "0123456789abcdef0123456789abcdef01234567"
  SIGNERS = 'owner namespaces="spec-gate" ssh-ed25519 AAAAexample'
  TEMPLATE = File.join(ROOT, "templates/newrepo/agents.md")

  # The words left in angle brackets are what an agent fills in while working.
  WORKING_PLACEHOLDERS = %w[number change reason].freeze

  def setup
    super
    stub_gh
    stub_openspec
    stub_tool "curl", <<~SH
      echo "$*" >> "$STUB_LOG/curl"
      [ -z "$CURL_FAILS" ] || exit 22
      printf '%s\\n' "$SIGNERS_LINE"
    SH
  end

  def test_refuses_a_secret_under_a_non_ascii_folder
    assert_refused_secret "Schlüssel/server.p12"
  end

  def test_refuses_a_secret_with_a_quote_in_its_name
    assert_refused_secret 'my"server.pem.p12'
  end

  def test_refuses_an_unusable_purpose_before_creating_anything
    [nil, "", "   ", "a" * 351, "two\nlines", "two\rlines"].each do |purpose|
      output, status = newrepo("--private", "--local-only", purpose:)

      refute status.success?, "#{purpose.inspect} was accepted:\n#{output}"
      assert_includes output, "--purpose"
      refute File.exist?(repo), "#{purpose.inspect} left a folder"
    end
  end

  def test_takes_350_characters_however_many_bytes_they_need
    create("--private", "--local-only", purpose: "ü" * 350)
  end

  def test_writes_the_purpose_under_the_name_as_given
    purpose = 'A & B / C \\ $HOME `x` \\1'
    create("--private", "--local-only", purpose:)

    assert agents.start_with?("# demo\n\n#{purpose}\n\n"), agents
  end

  def test_the_instructions_are_the_title_the_purpose_and_the_template
    create("--private", "--local-only")

    assert_equal "# demo\n\nDoes a thing\n\n#{File.read(TEMPLATE)}", agents
    assert_equal "@AGENTS.md\n", File.read(File.join(repo, "CLAUDE.md"))
  end

  def test_the_instructions_hold_no_placeholder
    assert_empty template.scan(/<([^>]*)>/).flatten.uniq - WORKING_PLACEHOLDERS
    refute_includes template, "`...`"
    refute_includes template, "TODO"
  end

  # The folder names come from the gate, so that the text can't fall behind it.
  def test_the_instructions_name_the_gate_command_and_every_guarded_folder
    assert_includes template, "`spec-gate check`"
    assert_includes flat(template), "a hidden folder"
    SpecGate::GUARDED_FOLDERS.each { |folder| assert_includes template, "`#{folder}/`" }
  end

  def test_the_instructions_forbid_signing
    assert_includes flat(template), "Never sign."
  end

  def test_the_instructions_ask_for_the_issue_the_epic_and_the_sub_issues_before_a_merge
    section = flat(template[/^## Before offering a pull request for merge$.*/m].to_s)

    assert_includes section, "comment on both"
    assert_includes section, "open sub-issues"
  end

  def test_the_first_commit_calls_the_gate_and_links_the_preset_at_one_commit
    create("--private", "--local-only")

    assert_includes committed("openspec/config.yaml"), "sha: #{SHA}"
    assert_includes committed(".github/workflows/spec-gate.yml"),
                    "uses: Y-O-W/dotfiles/.github/workflows/spec-gate.yml@#{SHA}\n"
  end

  def test_the_first_commit_holds_the_keys_of_dotfiles_at_that_commit
    create("--private", "--local-only")

    assert_equal "#{SIGNERS}\n", committed("openspec/allowed_signers")
    assert_includes File.read(File.join(@dir, "curl")),
                    "https://raw.githubusercontent.com/Y-O-W/dotfiles/#{SHA}/openspec/allowed_signers"
  end

  def test_stops_when_dotfiles_cannot_be_reached_or_names_no_commit
    [{ LINK_FAILS: "1" }, { LINKED_SHA: "" }, { CURL_FAILS: "1" }].each do |failure|
      output, status = newrepo("--private", "--local-only", **failure)

      refute status.success?, "#{failure} passed:\n#{output}"
      refute File.exist?(repo), "#{failure} left the folder"
    end
  end

  def test_stops_before_creating_anything_when_openspec_has_no_presets
    output, status = newrepo("--private", "--local-only", NO_PRESETS: "1")

    refute status.success?, output
    assert_includes output, "presets"
    refute_includes output, "removed ./demo"
    refute File.exist?(repo)
  end

  def test_the_readme_shows_the_workflow_that_newrepo_writes
    readme = File.read(File.join(ROOT, "README.md"), encoding: "UTF-8")

    assert_equal readme[/^```yaml\n(name: Spec gate\n.*?)^```$/m, 1],
                 File.read(File.join(ROOT, "templates/newrepo/spec-gate.yml"))
  end

  def test_a_public_repository_lets_only_the_gate_run_on_pull_request_target
    create("--public", purpose: "A tool & more", VISIBILITY: "PUBLIC")

    assert_includes gh_calls, "[--description][A tool & more]"
    policy = sent("policies")
    assert_equal "active", policy["enforcement"]
    assert_equal [".github/workflows/spec-gate.yml"], policy.dig("conditions", "workflow_path", "include")
    assert_equal [{ "type" => "restrict_action_events",
                    "parameters" => { "allowed_events" => ["pull_request_target"] } }], policy["rules"]
  end

  def test_a_public_repository_requires_the_check_on_an_up_to_date_branch
    create("--public", VISIBILITY: "PUBLIC")

    ruleset = sent("rulesets")
    rules = ruleset["rules"].to_h { |rule| [rule["type"], rule["parameters"]] }
    assert_equal "active", ruleset["enforcement"]
    assert_equal ["~DEFAULT_BRANCH"], ruleset.dig("conditions", "ref_name", "include")
    assert_equal %w[deletion non_fast_forward pull_request required_status_checks], rules.keys.sort
    assert rules.dig("required_status_checks", "strict_required_status_checks_policy")
    assert_equal [{ "context" => "spec-gate / spec-gate", "integration_id" => 15_368 }],
                 rules.dig("required_status_checks", "required_status_checks")
    assert_equal [{ "actor_id" => 5, "actor_type" => "RepositoryRole", "bypass_mode" => "always" }],
                 ruleset["bypass_actors"]
  end

  def test_a_private_repository_gets_no_settings_and_is_told_so
    output = create("--private", VISIBILITY: "PRIVATE")

    refute_includes gh_calls, "[api][repos/"
    assert_includes output, "nothing blocks a merge"
    assert_equal "true\n", git(repo, "config", "--local", "agent.protectMain")
  end

  def test_a_refused_setting_does_not_skip_the_other_and_is_named
    { "policies" => ["rulesets", /not set.*Actions policy/i],
      "rulesets" => ["policies", /not set.*ruleset/i] }.each do |refused, (other, named)|
      FileUtils.rm_rf([repo, File.join(@dir, "policies"), File.join(@dir, "rulesets")])
      output, status = newrepo("--public", VISIBILITY: "PUBLIC", REFUSE: refused)

      refute status.success?, output
      assert_match named, output
      assert File.exist?(File.join(@dir, other)), "#{other} was not sent after #{refused} failed"
      assert File.exist?(repo), "the repository is kept"
    end
  end

  private

  def gh_calls
    File.read(File.join(@dir, "gh"))
  end

  # What `gh api` was sent for a setting.
  def sent(setting)
    JSON.parse(File.read(File.join(@dir, setting)))
  end

  def committed(path)
    git(repo, "show", "main:#{path}")
  end

  def repo
    File.join(@dir, "demo")
  end

  def agents
    File.read(File.join(repo, "AGENTS.md"), encoding: "UTF-8")
  end

  def template
    File.read(TEMPLATE, encoding: "UTF-8")
  end

  def flat(text)
    text.gsub(/\s+/, " ")
  end

  # Returns [stdout and stderr, status].
  def newrepo(*args, purpose: "Does a thing", **extra)
    args += ["--purpose", purpose] unless purpose.nil?
    stub_env = { "STUB_LOG" => @dir, "LINKED_SHA" => SHA, "SIGNERS_LINE" => SIGNERS }
    run_in(@dir, File.join(ROOT, "bin/newrepo"), "demo", *args,
           extra_env: stub_env.merge(extra.transform_keys(&:to_s)))
  end

  def create(*args, **options)
    output, status = newrepo(*args, **options)
    assert status.success?, output
    output
  end

  # The openspec stub runs inside the new repository, before `git add .`.
  def assert_refused_secret(secret)
    output, status = newrepo("--private", "--local-only", SECRET: secret)

    refute status.success?, output
    assert_includes output, "  #{secret}\n"
    refute File.exist?(repo), "the half-built repository is removed"
  end

  # Logs each call as [argument][argument]; `gh api` also keeps what it was sent.
  def stub_gh
    stub_tool "gh", <<~SH
      printf '[%s]' "$@" >> "$STUB_LOG/gh"
      echo >> "$STUB_LOG/gh"
      case "$1 $2" in
        "repo license") echo "Copyright (c) [year] [fullname]" ;;
        "api user") echo octocat ;;
        "repo view") echo "$VISIBILITY" ;;
        "api repos/"*)
          cat > "$STUB_LOG/$(basename "$2")"
          [ "$(basename "$2")" != "$REFUSE" ] || { echo "HTTP 422" >&2; exit 1; } ;;
      esac
    SH
  end

  # An OpenSpec without presets answers `preset add --help` with its general help, and exit 0.
  def stub_openspec
    stub_tool "openspec", <<~SH
      case "$1 $2" in
        "preset add")
          if [ "$3" = --help ]; then
            [ -z "$NO_PRESETS" ] || { echo "Usage: openspec [options] [command]"; exit 0; }
            echo "Usage: openspec preset add <preset...> <repo-or-path>"
            exit 0
          fi
          [ -z "$LINK_FAILS" ] || exit 1
          printf 'presets:\\n  - repo: %s\\n    sha: %s\\n    use: [spec-gate]\\n\\n' "$4" "$LINKED_SHA" |
            cat - openspec/config.yaml > config.tmp && mv config.tmp openspec/config.yaml ;;
        "init --scope")
          mkdir -p openspec && echo "schema: spec-driven" > openspec/config.yaml
          if [ -n "$SECRET" ]; then mkdir -p "$(dirname "$SECRET")" && echo key > "$SECRET"; fi ;;
      esac
    SH
  end
end
