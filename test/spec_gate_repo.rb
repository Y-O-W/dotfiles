# frozen_string_literal: true

require "fileutils"
require "sandbox"
require "spec_gate"

# A temporary repository with a "change" branch off main, and throwaway keys.
module SpecGateRepo
  include Sandbox

  PLAN = "openspec/changes/add-thing"
  ARCHIVED = "openspec/changes/archive/2026-12-01-add-thing"

  def setup
    super
    @repo = File.join(@dir, "repo")
    FileUtils.mkdir_p(@repo)
    git(@repo, "init", "--quiet", "--initial-branch=main")
    add "lib/conventions.rb"
    commit "Start"
    git(@repo, "switch", "--quiet", "--create", "change")
  end

  private

  def add(path, content = "content\n")
    write(File.join(@repo, path), content)
  end

  def commit(message)
    git(@repo, "add", "--all")
    git(@repo, "commit", "--quiet", "--message", message)
  end

  # Commits the block's work on main and brings it into the change branch.
  def on_main
    git(@repo, "switch", "--quiet", "main")
    yield
    commit "On main"
    git(@repo, "switch", "--quiet", "change")
    git(@repo, "merge", "--quiet", "main")
  end

  def move(from, to)
    FileUtils.mkdir_p(File.dirname(File.join(@repo, to)))
    FileUtils.mv(File.join(@repo, from), File.join(@repo, to))
  end

  def change_code
    add "lib/conventions.rb", "changed\n"
  end

  # The paths the branch still needs approval for, committing what is pending.
  def unapproved
    git(@repo, "add", "--all")
    git(@repo, "commit", "--quiet", "--allow-empty", "--message", "Change")
    SpecGate.unapproved(@repo, base: "main", head: "HEAD").sort
  end

  def make_key(name, passphrase: "")
    path = File.join(@dir, name)
    output, status = run_in(@dir, "ssh-keygen", "-q", "-t", "ed25519", "-N", passphrase, "-f", path)
    assert status.success?, output
    path
  end

  def allowed_signer(key)
    %(owner namespaces="spec-gate" #{File.read("#{key}.pub")})
  end

  def trust(key)
    on_main { add SpecGate::SIGNERS, allowed_signer(key) }
  end

  # For an unencrypted throwaway key: what bin/spec-gate writes after the passphrase.
  def signature(key, message)
    file = File.join(@dir, "message")
    File.binwrite(file, message)
    FileUtils.rm_f("#{file}.sig")
    output, status = run_in(@dir, "ssh-keygen", "-q", "-Y", "sign", "-n", "spec-gate", "-f", key, file)
    assert status.success?, output
    File.read("#{file}.sig")
  end

  def plan(folder = PLAN, issue: "Issue: #12")
    add "#{folder}/proposal.md", "#{issue}\n\nAdd a thing.\n"
    add "#{folder}/tasks.md", "- [ ] 1.1 Add it\n"
    add "#{folder}/specs/thing/spec.md", "## ADDED Requirements\n"
  end

  def approve(key, folder = PLAN, name: "add-thing")
    root = File.join(@repo, folder)
    paths = Dir.glob("**/*", File::FNM_DOTMATCH, base: root).select { |path| File.file?(File.join(root, path)) }
    files = paths.to_h { |path| [path, File.binread(File.join(root, path))] }
    add "#{folder}/approval.sig", signature(key, SpecGate::Approval.plan_message(name, files))
  end
end
