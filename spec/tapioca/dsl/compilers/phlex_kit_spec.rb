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

                  sig { params(variant: T.untyped, block: T.nilable(T.proc.params(arg0: UIKit::Button).void)).void }
                  def Button(variant: _, &block); end

                  sig { params(args: T.untyped, kwargs: T.untyped, block: T.nilable(T.proc.params(arg0: UIKit::Card).void)).void }
                  def Card(*args, **kwargs, &block); end

                  class << self
                    sig { params(variant: T.untyped, block: T.nilable(T.proc.params(arg0: UIKit::Button).void)).void }
                    def Button(variant: _, &block); end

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

            it 'extracts parameter names from initialize methods' do
              add_ruby_file('param_kit.rb', <<~RUBY)
                module ParamKit
                  extend Phlex::Kit

                  class Alert < Phlex::HTML
                    def initialize(message, type: :info, dismissible: false)
                      @message = message
                      @type = type
                      @dismissible = dismissible
                    end

                    def view_template
                      div(class: "alert alert-\#{@type}") { @message }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module ParamKit
                  extend T::Sig

                  sig { params(message: T.untyped, type: T.untyped, dismissible: T.untyped, block: T.nilable(T.proc.params(arg0: ParamKit::Alert).void)).void }
                  def Alert(message, type: _, dismissible: _, &block); end

                  class << self
                    sig { params(message: T.untyped, type: T.untyped, dismissible: T.untyped, block: T.nilable(T.proc.params(arg0: ParamKit::Alert).void)).void }
                    def Alert(message, type: _, dismissible: _, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:ParamKit))
            end

            it 'extracts keyword required parameters' do
              add_ruby_file('kwparam_kit.rb', <<~RUBY)
                module KwParamKit
                  extend Phlex::Kit

                  class Modal < Phlex::HTML
                    def initialize(title:, size: :medium)
                      @title = title
                      @size = size
                    end

                    def view_template
                      div(class: "modal modal-\#{@size}") do
                        h2 { @title }
                        yield
                      end
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module KwParamKit
                  extend T::Sig

                  sig { params(title: T.untyped, size: T.untyped, block: T.nilable(T.proc.params(arg0: KwParamKit::Modal).void)).void }
                  def Modal(title:, size: _, &block); end

                  class << self
                    sig { params(title: T.untyped, size: T.untyped, block: T.nilable(T.proc.params(arg0: KwParamKit::Modal).void)).void }
                    def Modal(title:, size: _, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:KwParamKit))
            end

            it 'handles components with splat and double-splat parameters' do
              add_ruby_file('splat_kit.rb', <<~RUBY)
                module SplatKit
                  extend Phlex::Kit

                  class Wrapper < Phlex::HTML
                    def initialize(*children, **attributes)
                      @children = children
                      @attributes = attributes
                    end

                    def view_template
                      div(**@attributes) do
                        @children.each { |child| render(child) }
                      end
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module SplatKit
                  extend T::Sig

                  sig { params(children: T.untyped, attributes: T.untyped, block: T.nilable(T.proc.params(arg0: SplatKit::Wrapper).void)).void }
                  def Wrapper(*children, **attributes, &block); end

                  class << self
                    sig { params(children: T.untyped, attributes: T.untyped, block: T.nilable(T.proc.params(arg0: SplatKit::Wrapper).void)).void }
                    def Wrapper(*children, **attributes, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:SplatKit))
            end

            it 'extracts types from Sorbet signatures' do
              add_ruby_file('typed_kit.rb', <<~RUBY)
                module TypedKit
                  extend Phlex::Kit

                  class Input < Phlex::HTML
                    extend T::Sig

                    sig { params(name: String, value: T.nilable(String), required: T::Boolean).void }
                    def initialize(name:, value: nil, required: false)
                      @name = name
                      @value = value
                      @required = required
                    end

                    def view_template
                      input(name: @name, value: @value, required: @required)
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module TypedKit
                  extend T::Sig

                  sig { params(name: ::String, value: T.nilable(::String), required: T::Boolean, block: T.nilable(T.proc.params(arg0: TypedKit::Input).void)).void }
                  def Input(name:, value: _, required: _, &block); end

                  class << self
                    sig { params(name: ::String, value: T.nilable(::String), required: T::Boolean, block: T.nilable(T.proc.params(arg0: TypedKit::Input).void)).void }
                    def Input(name:, value: _, required: _, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:TypedKit))
            end

            it 'distinguishes between required and optional keyword parameters' do
              add_ruby_file('mixed_params_kit.rb', <<~RUBY)
                module MixedParamsKit
                  extend Phlex::Kit

                  class NewslettersTable < Phlex::HTML
                    extend T::Sig

                    sig { params(newsletters: T::Array[String], unsent: T::Boolean, include_stats: T::Boolean).void }
                    def initialize(newsletters, unsent: false, include_stats: false)
                      @newsletters = newsletters
                      @unsent = unsent
                      @include_stats = include_stats
                    end

                    def view_template
                      table { "Newsletters" }
                    end
                  end
                end
              RUBY

              expected = <<~RBI
                # typed: strong

                module MixedParamsKit
                  extend T::Sig

                  sig { params(newsletters: T::Array[::String], unsent: T::Boolean, include_stats: T::Boolean, block: T.nilable(T.proc.params(arg0: MixedParamsKit::NewslettersTable).void)).void }
                  def NewslettersTable(newsletters, unsent: _, include_stats: _, &block); end

                  class << self
                    sig { params(newsletters: T::Array[::String], unsent: T::Boolean, include_stats: T::Boolean, block: T.nilable(T.proc.params(arg0: MixedParamsKit::NewslettersTable).void)).void }
                    def NewslettersTable(newsletters, unsent: _, include_stats: _, &block); end
                  end
                end
              RBI

              assert_equal(expected, rbi_for(:MixedParamsKit))
            end
          end
        end
      end
    end
  end
end
