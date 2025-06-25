# frozen_string_literal: true

require 'rake/testtask'
require 'rubocop/rake_task'

Rake::TestTask.new(:test) do |t|
  t.libs << 'spec'
  t.libs << 'lib'
  t.test_files = FileList['spec/**/*_spec.rb']
  t.verbose = true
end

RuboCop::RakeTask.new

desc 'Run tests and linting'
task default: %i[test rubocop]

desc 'Run tests'
task spec: :test
