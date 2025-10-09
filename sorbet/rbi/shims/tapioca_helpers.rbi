# typed: true
# frozen_string_literal: true

# Manual type definitions for Tapioca test helpers
module Tapioca
  module Helpers
    module Test
      module DslCompiler
        extend T::Sig

        sig { params(compiler_class: T.class_of(Tapioca::Dsl::Compiler)).void }
        def use_dsl_compiler(compiler_class); end

        sig { params(constant_name: T.any(String, Symbol)).returns(String) }
        def rbi_for(constant_name); end

        sig { params(path: String, content: String).void }
        def add_ruby_file(path, content); end

        sig { returns(T::Array[String]) }
        def generated_errors; end

        sig { returns(T::Array[T.untyped]) }
        def gathered_constants; end

        sig { params(value: T.untyped, message: T.nilable(String)).void }
        def assert_empty(value, message = nil); end

        sig { params(expected: T.untyped, actual: T.untyped, message: T.nilable(String)).void }
        def assert_equal(expected, actual, message = nil); end
      end
    end
  end
end
