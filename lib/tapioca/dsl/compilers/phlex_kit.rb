# typed: true
# frozen_string_literal: true

require 'phlex'

module Tapioca
  module Dsl
    module Compilers
      class PhlexKit < Tapioca::Dsl::Compiler
        extend T::Sig

        ConstantType = type_member { { fixed: Module } }

        def self.gather_constants
          all_modules.select { |mod| mod.singleton_class < Phlex::Kit }
        end

        def decorate
          root.create_path(constant) do |rbi|
            rbi.create_extend('T::Sig') if component_constants.any?

            component_constants.each do |component|
              helper_name = helper_method_name(component)
              method_params = [
                create_rest_param('args', type: 'T.untyped'),
                create_kw_rest_param('kwargs', type: 'T.untyped'),
                create_block_param('block', type: "T.nilable(T.proc.params(arg0: #{component.name}).void)")
              ]

              # Instance method
              rbi.create_method(
                helper_name,
                parameters: method_params,
                return_type: 'void'
              )

              # Class method
              rbi.create_method(
                helper_name,
                parameters: method_params,
                return_type: 'void',
                class_method: true
              )
            end
          end
        end

        private

        def component_constants
          constant.constants
                  .map { |name| constant.const_get(name) }
                  .select { |c| c.is_a?(Class) && c < ::Phlex::HTML }
        end

        def helper_method_name(component)
          component.name.split('::').last
        end
      end
    end
  end
end
