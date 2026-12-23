# frozen_string_literal: true

require "fileutils"
require "open3"
require "tmpdir"

module SpecGate
  # The owner's side: approve a plan or waive a diff. Every guard serves one aim,
  # that only someone who types the passphrase gets a signature.
  class Signer
    Refused = Class.new(SpecGate::Error)

    KEY = ".ssh/spec_approval"
    ONE_PASSWORD_SOCKET = "Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"

    def self.default_key(env = ENV)
      env.fetch("SPEC_GATE_KEY") { File.join(env.fetch("HOME"), KEY) }
    end

    # SSH config can point at 1Password without SSH_AUTH_SOCK saying so, hence both.
    def self.default_sockets(env = ENV)
      [env["SSH_AUTH_SOCK"], File.join(env.fetch("HOME"), ONE_PASSWORD_SOCKET)]
    end

    # sockets and env are arguments, not environment variables, so the command cannot
    # be told to skip an agent or to take the passphrase from a program.
    def initialize(repo, key: Signer.default_key, sockets: Signer.default_sockets, input: $stdin, out: $stdout,
                   env: { "SSH_ASKPASS_REQUIRE" => "never" })
      @repo = SpecGate.git(repo, "rev-parse", "--show-toplevel").chomp
      @key = key
      @sockets = sockets
      @input = input
      @out = out
      @env = env
    end

    def approve(change)
      require_owner
      folder = "#{CHANGES}#{change}"
      unless change.match?(/\A[a-z0-9][a-z0-9-]*\z/) && change != "archive" && File.directory?(File.join(@repo, folder))
        refuse "no change named #{change}"
      end
      refuse "a change named #{change} is already archived: pick another name" if archived?(change)

      validate(change)
      files = plan_files(folder)
      unless Approval.names_issue?(files["proposal.md"].to_s)
        refuse "#{folder}/proposal.md names no issue: add a line like \"Issue: #12\""
      end
      show "Approving #{change}:", files.keys
      signature = signature_of(Approval.plan_message(change, files))
      File.binwrite(File.join(@repo, folder, Approval::SIGNATURE), signature)
      @out.puts "Signed. Commit #{folder}/#{Approval::SIGNATURE}."
    end

    def waive(reason, base:)
      require_owner
      refuse "give a reason" if reason.strip.empty?
      pending = SpecGate.git(@repo, "status", "--porcelain", "--untracked-files=no")
      refuse "commit your changes first: a waiver covers commits only" unless pending.empty?

      changed = SpecGate.changed_files(@repo, base:, head: "HEAD")
      fingerprint = Approval.diff_fingerprint(changed)
      show "Waiving (#{printable(reason)}):", changed.map(&:path)
      now = Time.now.utc
      message = Approval.waiver_message(reason, fingerprint, now.strftime("%FT%TZ"))
      write_waiver("#{WAIVERS}#{now.strftime("%Y%m%d%H%M%S")}-#{fingerprint[0, 12]}", message, signature_of(message))
    end

    private

    def require_owner
      refuse "signing needs a terminal" unless @input.tty?
      refuse "no approval key at #{@key} (see README)" unless File.file?(@key)
      require_passphrase
      require_key_outside_agents
    end

    # Only "incorrect passphrase" proves there is one; any other failure refuses too.
    def require_passphrase
      _, errors, status = Open3.capture3(@env, "ssh-keygen", "-y", "-P", "", "-f", @key)
      refuse "#{@key} has no passphrase" if status.success?
      refuse "cannot read #{@key}: #{errors.strip}" unless errors.include?("incorrect passphrase")
    end

    def require_key_outside_agents
      wanted = public_key
      @sockets.each do |socket|
        next if socket.to_s.empty? || !File.exist?(socket)

        listing, status = Open3.capture2e(@env.merge("SSH_AUTH_SOCK" => socket), "ssh-add", "-L")
        refuse "the SSH agent at #{socket} holds the approval key" if listing.lines.any? { |line| line.split[1] == wanted }
        next if status.success? || (status.exitstatus == 1 && listing.include?("no identities"))

        refuse "cannot ask the SSH agent at #{socket} (is the app serving it running?): #{listing.strip}"
      end
    end

    # An OpenSSH private key keeps its public key readable without the passphrase.
    # The .pub file beside it is not trusted: anything could have rewritten it.
    def public_key
      body = File.read(@key)[/-----BEGIN OPENSSH PRIVATE KEY-----(.*?)-----END/m, 1]
      data = body.to_s.unpack1("m")
      refuse "#{@key} is not an OpenSSH private key" unless data.start_with?("openssh-key-v1\0")

      # Each field is a 4 byte length and its bytes: cipher, kdf, kdf options.
      offset = "openssh-key-v1\0".bytesize
      3.times { offset += 4 + data.unpack1("N", offset:) }
      offset += 4 # number of keys
      [data.byteslice(offset + 4, data.unpack1("N", offset:))].pack("m0")
    end

    # check would refuse the signature later, so say so before the passphrase.
    def archived?(change)
      Dir.glob("*", base: File.join(@repo, ARCHIVE)).any? { |folder| SpecGate.change_name(folder) == change }
    end

    def validate(change)
      output, status = Open3.capture2e(@env, "openspec", "validate", change, "--type", "change", "--strict",
                                       "--no-interactive", chdir: @repo)
      refuse "#{change} does not pass strict validation:\n#{output}" unless status.success?
    end

    # What a commit of the folder would hold, so ignored files such as .DS_Store stay out.
    def plan_files(folder)
      listed = SpecGate.git(@repo, "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--", "#{folder}/")
      listed.split("\0").uniq.filter_map do |path|
        full_path = File.join(@repo, path)
        next unless File.exist?(full_path) || File.symlink?(full_path)

        refuse "#{path} must be a plain file" unless File.ftype(full_path) == "file" && !File.executable?(full_path)
        [path.delete_prefix("#{folder}/"), File.binread(full_path)]
      end.to_h
    end

    # ssh-keygen asks for the passphrase itself, on the terminal. No agent takes part.
    def signature_of(message)
      Dir.mktmpdir do |dir|
        file = File.join(dir, "message")
        File.binwrite(file, message)
        signed = system(@env.merge("SSH_AUTH_SOCK" => nil),
                        "ssh-keygen", "-q", "-Y", "sign", "-n", NAMESPACE, "-f", @key, file)
        refuse "signing failed" unless signed

        File.binread("#{file}.sig")
      end
    end

    def write_waiver(name, message, signature)
      FileUtils.mkdir_p(File.join(@repo, WAIVERS))
      File.binwrite(File.join(@repo, name), message)
      File.binwrite(File.join(@repo, "#{name}.sig"), signature)
      @out.puts "Signed. Commit #{name} and #{name}.sig."
    end

    # The owner signs what they read, so nothing in it may move the cursor.
    def show(heading, paths)
      @out.puts heading
      paths.sort.each { |path| @out.puts "  #{printable(path)}" }
    end

    def printable(text)
      text.b.match?(/[[:cntrl:]]/) ? text.inspect : text
    end

    def refuse(reason)
      raise Refused, reason
    end
  end
end
