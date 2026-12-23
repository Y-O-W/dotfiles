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

    # Every changed path with what it was and what it became. Only added waiver files stay
    # out, as a waiver cannot name itself; editing or deleting one is part of the diff.
    def self.diff_fingerprint(changed)
      named = changed.reject { |file| file.path.start_with?(WAIVERS) && file.old_mode == "000000" }
      lines = named.sort_by(&:path).map do |file|
        "#{file.old_mode} #{file.new_mode} #{file.old_id} #{file.new_id} #{file.path}\0"
      end
      Digest::SHA256.hexdigest(lines.join)
    end

    # The whole waiver file. The time keeps an old waiver from being identical to a new one.
    def self.waiver_message(reason, fingerprint, time)
      "spec-gate waiver\nreason: #{reason.split.join(" ")}\nsigned: #{time}\ndiff: #{fingerprint}\n"
    end

    # A plan counts, and is signed, only when its proposal names the issue to update:
    # a line "Issue: #<number>" or "Issue: <owner>/<repo>#<number>". proposal is the
    # binary content of proposal.md. Whether the issue exists is not checked.
    def self.names_issue?(proposal)
      # ^ and $ on purpose: any one line may be the issue line, but nothing else may be on it.
      proposal.match?(%r{^Issue: (?:[\w.-]+/[\w.-]+)?#\d+[ \t\r]*$})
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

      name = SpecGate.change_name(folder)
      return false if used_name?(name)

      files = tree.reject { |path, _| path == SIGNATURE }.transform_values { |_, id| blob(id) }
      self.class.names_issue?(files["proposal.md"].to_s) &&
        signed?(self.class.plan_message(name, files), blob(signature.last))
    end

    # A name is spent once the base has archived it. The signature covers the name, so a
    # copy under another one is unsigned, and no edit of the old archive frees it.
    def used_name?(name)
      SpecGate.archived_folders(@repo, @base).any? { |folder| SpecGate.change_name(folder) == name }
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
