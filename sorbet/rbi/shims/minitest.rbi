# typed: true
# frozen_string_literal: true

# Manual type definitions for Minitest::Spec
module Minitest
  class Spec < ::Minitest::Test
    extend T::Sig

    sig { params(name: String, block: T.proc.void).void }
    def self.it(name, &block); end

    sig { params(name: String, block: T.proc.void).void }
    def self.describe(name, &block); end

    sig { params(block: T.proc.void).void }
    def self.before(&block); end

    sig { params(block: T.proc.void).void }
    def self.after(&block); end
  end
end
