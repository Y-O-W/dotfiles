# frozen_string_literal: true

require "open3"
require "optparse"

# Decides which changes may reach main without the owner's signed approval.
# Spec: openspec "spec-gate".
module SpecGate
  # No decision could be reached, so the check fails.
  Error = Class.new(StandardError)

  # A mode is git's: "100644" file, "100755" executable, "120000" symlink,
  # "160000" submodule, "000000" not there (added or deleted).
  ChangedFile = Data.define(:path, :old_mode, :new_mode, :old_id, :new_id)

  PLAIN_MODES = %w[100644 000000].freeze
  CHANGES = "openspec/changes/"
  ARCHIVE = "#{CHANGES}archive/".freeze
  WAIVERS = "openspec/waivers/"
  # A plan or a waiver is how approval is asked for, so it needs none itself.
  PLAN_FOLDERS = [CHANGES, WAIVERS].freeze
  # Skills and deployed files steer agents even as a README; openspec holds the main specs.
  GUARDED_FOLDERS = %w[skills home openspec].freeze

  USAGE = <<~TEXT
    Usage: spec-gate check [--base <ref>] [--head <ref>] [--repo <path>]
           spec-gate approve <change> [--repo <path>]
           spec-gate waive "<reason>" [--base <ref>] [--repo <path>]

    check exits 0 if the diff needs no further approval, 1 if it does, 2 if it cannot tell.
    approve signs the plan of openspec/changes/<change>, which counts once the diff archives it;
    waive signs the committed diff.
    Both ask the owner for the passphrase of ~/.ssh/spec_approval, or SPEC_GATE_KEY.
    The base defaults to origin/main, the head to HEAD and the repo to the current one.
  TEXT

  module_function

  # The bin/spec-gate command line. Returns the exit status.
  def run(argv, out: $stdout, err: $stderr)
    options = {}
    parser = OptionParser.new do |opts|
      opts.on("--base REF")
      opts.on("--head REF")
      opts.on("--repo PATH")
      opts.on("-h", "--help") # or OptionParser prints its own and exits 0 mid-run
    end
    arguments = parser.parse(argv, into: options)
    if options[:help]
      out.puts USAGE
      return 0
    end

    dispatch(arguments, options, out:, err:)
  rescue StandardError => e
    err.puts "spec-gate: #{e.message}"
    2
  end

  # An option that a command would ignore is a usage error.
  def dispatch(arguments, options, out:, err:)
    base = options.fetch(:base, "origin/main")
    repo = options.fetch(:repo, Dir.pwd)
    case arguments
    in ["check"]
      report(unapproved(repo, base:, head: options.fetch(:head, "HEAD")), out:, err:)
    in ["approve", change] unless options.key?(:base) || options.key?(:head)
      Signer.new(repo, out:).approve(change)
      0
    in ["waive", reason] unless options.key?(:head)
      Signer.new(repo, out:).waive(reason, base:)
      0
    else
      err.puts USAGE
      2
    end
  end

  def report(paths, out:, err:)
    if paths.empty?
      out.puts "spec-gate: passed"
      return 0
    end

    err.puts "spec-gate: these files need approval:"
    paths.each { |path| err.puts "  #{path}" }
    1
  end

  # The paths that need approval between head and its merge base with base.
  def unapproved(repo, base:, head:)
    base = commit_id(repo, base)
    head = commit_id(repo, head)
    changed = changed_files(repo, base:, head:)
    archived = archived_folders(repo, base)
    needing = changed.reject { |file| exempt?(file, archived) }.map(&:path)
    return needing if needing.empty?

    Approval.new(repo, base:, head:).uncovered(needing, changed:)
  end

  # Whether a changed file cannot alter behaviour, so needs no signature.
  def exempt?(file, archived)
    # A symlink, executable or submodule on either side is never exempt.
    return false unless PLAIN_MODES.include?(file.old_mode) && PLAIN_MODES.include?(file.new_mode)
    return false if finished_approval?(file, archived)

    file.path.start_with?(*PLAN_FOLDERS) || documentation?(file.path)
  end

  # Whether the file belongs to an approval the base has finished with, so that changing
  # it needs a new one: anything in an archived change's folder, or a waiver already there.
  # archived is the base's archive folders, each ending in a slash.
  def finished_approval?(file, archived)
    # A waiver is judged by itself: one this diff adds is new.
    return file.old_mode != "000000" if file.path.start_with?(WAIVERS)

    # An archive is judged by its folder, so that a file added to it counts too.
    file.path.start_with?(*archived)
  end

  # Names what is safe, never what steers an agent: those names change, and a file
  # nobody has heard of must need approval. Hidden folders hold tool configuration.
  def documentation?(path)
    *folders, name = path.split("/")
    return false if folders.any? { |folder| folder.start_with?(".") || GUARDED_FOLDERS.include?(folder.downcase) }

    path == "LICENSE" || name == "README.md"
  end

  # Without rename detection a rename is a delete and an add, each judged by its own name.
  def changed_files(repo, base:, head:)
    merge_base = git(repo, "merge-base", commit_id(repo, base), commit_id(repo, head)).strip
    raw = git(repo, "diff", "--raw", "-z", "--no-renames", "--no-relative", "--ignore-submodules=none",
              "--no-abbrev", merge_base, commit_id(repo, head), "--")

    raw.split("\0").each_slice(2).map do |modes, path|
      old_mode, new_mode, old_id, new_id = modes.delete_prefix(":").split
      ChangedFile.new(path:, old_mode:, new_mode:, old_id:, new_id:)
    end
  end

  # The folders of the changes a commit has archived, each ending in a slash.
  def archived_folders(repo, commit)
    listing = git(repo, "ls-tree", "-d", "-z", "--name-only", "--full-tree", commit, "--", ARCHIVE)
    listing.split("\0").map { |path| "#{path}/" }
  end

  # A change's name, without the date that archiving puts in front of it.
  def change_name(folder)
    File.basename(folder).sub(/\A\d{4}-\d{2}-\d{2}-/, "")
  end

  def commit_id(repo, ref)
    git(repo, "rev-parse", "--verify", "--end-of-options", "#{ref}^{commit}").strip
  rescue Error => e
    raise Error, "cannot read commit #{ref}: #{e.message}"
  end

  # Binary, because a path in git need not be valid UTF-8.
  def git(repo, *args)
    output, errors, status = Open3.capture3("git", "-C", repo, *args, binmode: true)
    raise Error, "git #{args.first} failed: #{errors.strip}" unless status.success?

    output
  rescue SystemCallError => e
    raise Error, "git could not run: #{e.message}"
  end
end

require_relative "spec_gate/approval"
require_relative "spec_gate/signer"
