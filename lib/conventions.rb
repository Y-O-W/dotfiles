# frozen_string_literal: true

# The repo's language rule: Ruby and shell, plus the environment's own file types.
# Spec: openspec "code-conventions".
module Conventions
  GRANDFATHERED_LIST = "test/grandfathered.txt"
  EXCEPTIONS_LIST = "test/exceptions.txt"

  INTERPRETERS = %w[ruby sh bash zsh].freeze
  LINTED_INTERPRETERS = %w[sh bash].freeze      # shellcheck can't check zsh
  LIBRARY_EXTENSIONS = %w[.sh .bash].freeze     # sourced, so without a shebang

  # Files without an extension (dot_zshrc, Brewfile, bin/ commands) are judged by shebang alone.
  EXTENSIONS = [
    "",
    ".rb", ".rake", ".ru", ".gemspec", ".erb",           # Ruby and Rails
    ".sh", ".bash", ".zsh",                              # shell
    ".vim", ".ghostty", ".plist", ".toml",               # tool configuration
    ".json", ".yml", ".yaml", ".lock", ".sig",           # data
    ".md", ".txt", ".html", ".css", ".svg", ".png"       # documents and assets
  ].freeze

  module_function

  # path is relative to the repo root; first_line is where a shebang would be.
  def allowed?(path, first_line)
    return false if first_line.start_with?("#!") && !INTERPRETERS.include?(interpreter(first_line))

    # A chezmoi template is judged by the file it renders to.
    EXTENSIONS.include?(File.extname(path.delete_suffix(".tmpl")))
  end

  # "#!/usr/bin/env -S ruby --jit" and "#!/usr/bin/ruby" both give "ruby".
  def interpreter(shebang)
    command, *arguments = shebang.delete_prefix("#!").split
    command = arguments.find { |argument| !argument.start_with?("-") && !argument.include?("=") } if command&.end_with?("/env")
    File.basename(command.to_s)
  end

  # Tracked and new files that break the rule and are on neither list.
  def violations(root)
    skipped = listed(root, GRANDFATHERED_LIST) + listed(root, EXCEPTIONS_LIST)
    (repository_files(root) - skipped).reject do |path|
      full_path = File.join(root, path)
      !File.file?(full_path) || allowed?(path, File.open(full_path, "rb") { |file| file.gets.to_s })
    end
  end

  # One path per line; "#" starts a comment.
  def listed(root, list)
    File.readlines(File.join(root, list), chomp: true).filter_map do |line|
      path = line.sub(/#.*/, "").strip
      path unless path.empty?
    end
  end

  # The sh and bash files to lint. A shebang decides over the name; chezmoi templates are
  # left out because shellcheck can't read them before they are rendered.
  def shell_scripts(root)
    repository_files(root).select do |path|
      full_path = File.join(root, path)
      next false if path.end_with?(".tmpl") || !File.file?(full_path)

      first_line = File.open(full_path, "rb") { |file| file.gets.to_s }
      next LINTED_INTERPRETERS.include?(interpreter(first_line)) if first_line.start_with?("#!")

      LIBRARY_EXTENSIONS.include?(File.extname(path))
    end
  end

  def untested_libs(root)
    Dir.glob("lib/**/*.rb", base: root).reject do |path|
      File.file?(File.join(root, path.sub(/\Alib/, "test").sub(/\.rb\z/, "_test.rb")))
    end
  end

  def repository_files(root)
    command = ["git", "-C", root, "ls-files", "-z", "--cached", "--others", "--exclude-standard"]
    output = IO.popen(command, &:read)
    raise "git ls-files failed in #{root}" unless $?.success?

    output.split("\0")
  end
end
