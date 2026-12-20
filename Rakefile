# frozen_string_literal: true

require "minitest/test_task"

Minitest::TestTask.create

desc "Validate the OpenSpec specs and changes"
task :specs do
  sh "openspec validate --all --strict"
end

task default: %i[specs test]
