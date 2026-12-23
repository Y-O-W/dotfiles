# frozen_string_literal: true

require "digest"
require "open3"
require "tmpdir"

module SpecGate
  SIGNERS = "openspec/allowed_signers"
  NAMESPACE = "spec-gate"

  # What the owner signs, and which of a diff's paths those signatures cover.
  # Everything is read from the two commits, never from the working tree.
  class Approval
    ARCHIVE = "#{CHANGES}archive/".freeze
    SPECS = "openspec/specs/"
    SIGNATURE = "approval.sig"
    FOLDER = %r{\Aopenspec/changes/(?:archive/[^/]+|(?!archive/)[^/]+)(?=/)}

    # The plan is every file of the change but its signature. Ticking a task keeps it.
    # files: { path inside the change folder => content }
    def self.plan_message(name, files)
      lines = files.reject { |path, _| path == SIGNATURE }.sort.map do |path, content|
        content = content.b.gsub(/^([ \t]*[-*] )\[[xX]\]/, '\1[ ]') if path == "tasks.md"
        "#{Digest::SHA256.hexdigest(content)} #{path.b}\0"
      end
      "plan #{name.b}\0#{lines.join}"
    end

    # Every changed path with what it was and what it became. The waivers themselves stay out.
    def self.diff_fingerprint(changed)
      lines = changed.reject { |file| file.path.start_with?(WAIVERS) }.sort_by(&:path).map do |file|
        "#{file.old_mode} #{file.new_mode} #{file.old_id} #{file.new_id} #{file.path}\0"
      end
      Digest::SHA256.hexdigest(lines.join)
    end

    # The whole waiver file. The time keeps an old waiver from being identical to a new one.
    def self.waiver_message(reason, fingerprint, time)
      "spec-gate waiver\nreason: #{reason.split.join(" ")}\nsigned: #{time}\ndiff: #{fingerprint}\n"
    end

    def initialize(repo, base:, head:)
      @repo = repo
      @base = base
      @head = head
    end

    # The paths still needing approval, out of those that are not exempt.
    def uncovered(paths, changed:)
      return [] if waived?(changed)

      folders = changed.filter_map { |file| file.path[FOLDER] }.uniq
      plans = folders.select { |folder| newly_archived?(folder) && signed_plan?(folder) }
      return paths if plans.empty?

      # A signed plan covers everything except a main spec it holds no delta for.
      paths.select { |path| path.start_with?(SPECS) && !delta?(plans, path) }
    end

    private

    # A waiver counts when this diff adds it, its content is new to the base and it names this diff.
    def waived?(changed)
      wanted = "diff: #{self.class.diff_fingerprint(changed)}\n"
      on_base = tree(@base, WAIVERS.chomp("/")).values.map(&:last)
      signatures = tree(@head, WAIVERS.chomp("/"))

      changed.any? do |file|
        next false unless file.path.start_with?(WAIVERS) && file.old_mode == "000000" && file.new_mode == "100644"
        next false if on_base.include?(file.new_id)

        signature = signatures["#{file.path.delete_prefix(WAIVERS)}.sig"]
        content = blob(file.new_id)
        signature && content.lines.first == "spec-gate waiver\n" && content.lines.last == wanted &&
          signed?(content, blob(signature.last))
      end
    end

    # Only the diff that archives a change may use its approval, so it is used once:
    # a signed change waiting on main must not cover whatever touches it next.
    def newly_archived?(folder)
      folder.start_with?(ARCHIVE) && tree(@base, folder).empty?
    end

    def signed_plan?(folder)
      tree = tree(@head, folder)
      signature = tree[SIGNATURE]
      return false unless signature && tree.values.all? { |mode, _| mode == "100644" }

      name = change_name(folder)
      message = message_for(name, tree)
      signed?(message, blob(signature.last)) && !archived_on_base?(name, message)
    end

    def change_name(folder)
      File.basename(folder).sub(/\A\d{4}-\d{2}-\d{2}-/, "")
    end

    def message_for(name, tree)
      self.class.plan_message(name, tree.reject { |path, _| path == SIGNATURE }.transform_values { |_, id| blob(id) })
    end

    # A finished change's folder copied back must not approve anything again.
    def archived_on_base?(name, message)
      folders = tree(@base, ARCHIVE.chomp("/")).keys.map { |path| path.split("/").first }.uniq
      folders.any? do |folder|
        change_name(folder) == name && message_for(name, tree(@base, "#{ARCHIVE}#{folder}")) == message
      end
    end

    def delta?(plans, path)
      capability = File.dirname(path.delete_prefix(SPECS))
      plans.any? { |folder| tree(@head, folder).key?("specs/#{capability}/spec.md") }
    end

    # Signed by a key that the base allows.
    def signed?(message, signature)
      signers = tree(@base, "openspec")[File.basename(SIGNERS)]
      return false unless signers

      Dir.mktmpdir do |dir|
        allowed = File.join(dir, "allowed_signers")
        file = File.join(dir, "signature")
        File.binwrite(allowed, blob(signers.last))
        File.binwrite(file, signature)
        found, _, status = Open3.capture3("ssh-keygen", "-Y", "find-principals", "-s", file, "-f", allowed)
        status.success? && found.lines(chomp: true).any? do |principal|
          Open3.capture3("ssh-keygen", "-Y", "verify", "-f", allowed, "-I", principal, "-n", NAMESPACE, "-s", file,
                         stdin_data: message, binmode: true).last.success?
        end
      end
    end

    # { path inside folder => [mode, blob id] }, empty when the commit has no such folder.
    def tree(commit, folder)
      listing = SpecGate.git(@repo, "ls-tree", "-r", "-z", "--full-tree", commit, "--", "#{folder}/")
      listing.split("\0").to_h do |entry|
        meta, path = entry.split("\t", 2)
        mode, _, id = meta.split
        [path.delete_prefix("#{folder}/"), [mode, id]]
      end
    end

    def blob(id)
      SpecGate.git(@repo, "cat-file", "blob", id)
    end
  end
end
