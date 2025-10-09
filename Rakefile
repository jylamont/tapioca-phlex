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

desc 'Run Sorbet type checking'
task :typecheck do
  sh 'bundle exec srb tc'
end

desc 'Run tests, linting, and type checking'
task default: %i[rubocop typecheck test]

desc 'Run tests'
task spec: :test
