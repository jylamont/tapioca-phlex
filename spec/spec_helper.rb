# typed: true
# frozen_string_literal: true

require 'bundler/setup'
require 'debug'
require 'minitest/autorun'
require 'minitest/spec'

require 'tapioca'
require 'tapioca/internal'
require 'tapioca/helpers/test/dsl_compiler'
require 'tapioca/helpers/test/template'

require 'minitest/reporters'

Minitest::Reporters.use! Minitest::Reporters::DefaultReporter.new(color: true)

# Require our compiler
require 'tapioca/dsl/compilers/phlex_kit'

class DslSpec < Minitest::Spec
  extend T::Sig
  include Tapioca::Helpers::Test::DslCompiler

  class << self
    extend T::Sig

    sig { returns(T.class_of(DslSpec)) }
    def spec_test_class
      # Get the class that directly inherits from DslSpec
      class_ancestors = T.cast(ancestors.grep(Class), T::Array[T.class_of(DslSpec)])

      klass = class_ancestors
              .take_while { |ancestor| ancestor != DslSpec }
              .last

      T.must(klass)
    end

    sig { returns(String) }
    def target_class_name
      # Get the name of the class under test from the name of the test class
      T.must(spec_test_class.name).gsub(/Spec$/, '')
    end

    sig { returns(T.class_of(Tapioca::Dsl::Compiler)) }
    def target_class
      Object.const_get(target_class_name)
    end

    sig { returns(String) }
    def target_class_file
      underscore(target_class_name)
    end

    sig { params(class_name: String).returns(String) }
    def underscore(class_name)
      return class_name unless /[A-Z-]|::/.match?(class_name)

      word = class_name.to_s.gsub('::', '/')
      word.gsub!(/([A-Z\d]+)([A-Z][a-z])/, '\1_\2')
      word.gsub!(/([a-z\d])([A-Z])/, '\1_\2')
      word.tr!('-', '_')
      word.downcase!
      word
    end
  end

  before do
    # Require the file that the target class should be loaded from
    require(self.class.target_class_file)
    use_dsl_compiler(self.class.target_class)
    @expecting_errors = false
  end

  after do
    assert_empty(generated_errors) unless @expecting_errors
    generated_errors.clear
  end

  sig { returns(T::Boolean) }
  def expect_dsl_compiler_errors!
    @expecting_errors = true
  end
end
