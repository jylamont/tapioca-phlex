# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = 'tapioca-phlex'
  spec.version = '0.1.0'
  spec.authors = ['James Lamont']
  spec.email = ['james@getvero.com']

  spec.summary = 'Tapioca DSL compiler for Phlex::Kit helpers'
  spec.description = <<~DESC
    Adds Sorbet RBI generation for helper methods created when a Phlex::Kit
    module is included (e.g., Button()).
  DESC
  spec.homepage = 'https://github.com/jylamont/tapioca-phlex'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.1.0'

  # --- Files ---------------------------------------------------------------
  spec.files = Dir.chdir(__dir__) do
    Dir['lib/**/*', 'LICENSE*', 'README*']
  end
  spec.require_paths = ['lib']

  spec.add_dependency 'phlex', '>= 2.0'
  spec.add_dependency 'sorbet-runtime'
  spec.add_dependency 'tapioca', '>= 0.12'

  spec.metadata['rubygems_mfa_required'] = 'true'
end
