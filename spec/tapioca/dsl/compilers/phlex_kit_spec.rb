# typed: strict
# frozen_string_literal: true

require 'spec_helper'

module Tapioca
  module Dsl
    module Compilers
      class PhlexKitSpec < ::DslSpec
        describe 'Tapioca::Dsl::Compilers::PhlexKit' do
          sig { void }
          def before_setup
            require 'phlex'
          end

          describe 'initialize' do
            it 'gathers no constants if there are no modules extending Phlex::Kit' do
              assert_empty(gathered_constants)
            end

            it 'gathers only modules whose singleton class extends Phlex::Kit' do
              add_ruby_file('ui.rb', <<~RUBY)
                class RegularClass
                end

                module RegularModule
                end

                module UIKit
                  extend Phlex::Kit
                end

                module AnotherKit
                  extend Phlex::Kit
                end
              RUBY

              assert_equal(%w[AnotherKit UIKit], gathered_constants.sort)
            end

            it "does not gather modules that don't extend Phlex::Kit" do
              add_ruby_file('components.rb', <<~RUBY)
                module Components
                  class Button < Phlex::HTML
                  end
                end

                module NotAKit
                  class Card < Phlex::HTML
                  end
                end
              RUBY

              assert_equal([], gathered_constants)
            end
          end

          describe 'decorate' do
            it 'generates empty RBI file if there are no component constants in the kit' do
              add_ruby_file('empty_kit.rb', <<~RUBY)
                module EmptyKit
                  extend Phlex::Kit
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module EmptyKit; end
              RBI

              assert_equal(expected, rbi_for(:EmptyKit))
            end

            it 'generates helper methods for component constants' do
              add_ruby_file('ui_kit.rb', <<~RUBY)
                module UIKit
                  extend Phlex::Kit

                  class Button < Phlex::HTML
                    def initialize(variant: :primary)
                      @variant = variant
                    end

                    def view_template
                      button(class: "btn btn-\#{@variant}") { yield }
                    end
                  end

                  class Card < Phlex::HTML
                    def view_template
                      div(class: "card") { yield }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module UIKit
                  extend T::Sig

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: UIKit::Button).void)).void }
                  def Button(*args, **kwargs, &block); end

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: UIKit::Card).void)).void }
                  def Card(*args, **kwargs, &block); end

                  class << self
                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: UIKit::Button).void)).void }
                    def Button(*args, **kwargs, &block); end

                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: UIKit::Card).void)).void }
                    def Card(*args, **kwargs, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:UIKit))
            end

            it "strips 'Component' suffix from helper method names" do
              add_ruby_file('components_kit.rb', <<~RUBY)
                module ComponentsKit
                  extend Phlex::Kit

                  class ButtonComponent < Phlex::HTML
                    def view_template
                      button { "Click me" }
                    end
                  end

                  class CardComponent < Phlex::HTML
                    def view_template
                      div(class: "card") { yield }
                    end
                  end

                  class AlertComponent < Phlex::HTML
                    def view_template
                      div(class: "alert") { yield }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module ComponentsKit
                  extend T::Sig

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: ComponentsKit::AlertComponent).void)).void }
                  def AlertComponent(*args, **kwargs, &block); end

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: ComponentsKit::ButtonComponent).void)).void }
                  def ButtonComponent(*args, **kwargs, &block); end

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: ComponentsKit::CardComponent).void)).void }
                  def CardComponent(*args, **kwargs, &block); end

                  class << self
                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: ComponentsKit::AlertComponent).void)).void }
                    def AlertComponent(*args, **kwargs, &block); end

                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: ComponentsKit::ButtonComponent).void)).void }
                    def ButtonComponent(*args, **kwargs, &block); end

                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: ComponentsKit::CardComponent).void)).void }
                    def CardComponent(*args, **kwargs, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:ComponentsKit))
            end

            it 'only generates helpers for Phlex::HTML subclasses, not other constants' do
              add_ruby_file('mixed_kit.rb', <<~RUBY)
                module MixedKit
                  extend Phlex::Kit

                  SOME_CONSTANT = "value"

                  class Button < Phlex::HTML
                    def view_template
                      button { "Click me" }
                    end
                  end

                  class NotAComponent
                    def initialize
                    end
                  end

                  module NestedModule
                  end

                  class Card < Phlex::HTML
                    def view_template
                      div(class: "card") { yield }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module MixedKit
                  extend T::Sig

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: MixedKit::Button).void)).void }
                  def Button(*args, **kwargs, &block); end

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: MixedKit::Card).void)).void }
                  def Card(*args, **kwargs, &block); end

                  class << self
                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: MixedKit::Button).void)).void }
                    def Button(*args, **kwargs, &block); end

                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: MixedKit::Card).void)).void }
                    def Card(*args, **kwargs, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:MixedKit))
            end

            it 'handles components with namespaced names correctly' do
              add_ruby_file('namespaced_kit.rb', <<~RUBY)
                module NamespacedKit
                  extend Phlex::Kit

                  class Form < Phlex::HTML
                    class InputComponent < Phlex::HTML
                      def view_template
                        input
                      end
                    end

                    class SubmitButtonComponent < Phlex::HTML
                      def view_template
                        button(type: "submit") { "Submit" }
                      end
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module NamespacedKit
                  extend T::Sig

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: NamespacedKit::Form).void)).void }
                  def Form(*args, **kwargs, &block); end

                  class << self
                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: NamespacedKit::Form).void)).void }
                    def Form(*args, **kwargs, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:NamespacedKit))
            end

            it "handles components that don't end with 'Component'" do
              add_ruby_file('simple_kit.rb', <<~RUBY)
                module SimpleKit
                  extend Phlex::Kit

                  class Button < Phlex::HTML
                    def view_template
                      button { "Click me" }
                    end
                  end

                  class Link < Phlex::HTML
                    def view_template
                      a { yield }
                    end
                  end

                  class IconComponent < Phlex::HTML
                    def view_template
                      svg { yield }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module SimpleKit
                  extend T::Sig

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SimpleKit::Button).void)).void }
                  def Button(*args, **kwargs, &block); end

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SimpleKit::IconComponent).void)).void }
                  def IconComponent(*args, **kwargs, &block); end

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SimpleKit::Link).void)).void }
                  def Link(*args, **kwargs, &block); end

                  class << self
                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SimpleKit::Button).void)).void }
                    def Button(*args, **kwargs, &block); end

                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SimpleKit::IconComponent).void)).void }
                    def IconComponent(*args, **kwargs, &block); end

                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SimpleKit::Link).void)).void }
                    def Link(*args, **kwargs, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:SimpleKit))
            end

            it 'handles empty Component suffix correctly' do
              add_ruby_file('edge_case_kit.rb', <<~RUBY)
                module EdgeCaseKit
                  extend Phlex::Kit

                  class Component < Phlex::HTML
                    def view_template
                      div { "Base component" }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module EdgeCaseKit
                  extend T::Sig

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: EdgeCaseKit::Component).void)).void }
                  def Component(*args, **kwargs, &block); end

                  class << self
                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: EdgeCaseKit::Component).void)).void }
                    def Component(*args, **kwargs, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:EdgeCaseKit))
            end

            it 'ignores non-HTML Phlex components' do
              add_ruby_file('svg_kit.rb', <<~RUBY)
                module SvgKit
                  extend Phlex::Kit

                  class Icon < Phlex::SVG
                    def view_template
                      svg { circle }
                    end
                  end

                  class Button < Phlex::HTML
                    def view_template
                      button { "Click me" }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module SvgKit
                  extend T::Sig

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SvgKit::Button).void)).void }
                  def Button(*args, **kwargs, &block); end

                  class << self
                    sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: SvgKit::Button).void)).void }
                    def Button(*args, **kwargs, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:SvgKit))
            end
          end
        end
      end
    end
  end
end
