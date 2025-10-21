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
              method_params = build_parameters_for_component(component)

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

        def build_parameters_for_component(component)
          params = extract_initialize_parameters(component)
          params << create_block_param('block', type: "T.nilable(T.proc.params(arg0: #{component.name}).void)")
          params
        end

        def extract_initialize_parameters(component)
          # Check if the component has its own initialize method (not inherited from Phlex::HTML)
          return default_parameters unless component.instance_method(:initialize).owner == component

          # First, try to extract from Sorbet signature if present
          sig_params = extract_parameters_from_signature(component)
          return sig_params unless sig_params.empty?

          # Fall back to extracting from method parameters
          extract_parameters_from_method(component)
        end

        # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
        def extract_parameters_from_signature(component)
          return [] unless defined?(T::Private::Methods)
          return [] unless T::Private::Methods.respond_to?(:signature_for_method)

          sig = T::Private::Methods.signature_for_method(component.instance_method(:initialize))
          return [] unless sig

          parameters = []

          # Build a set of required parameter names from the signature
          required_params = sig.parameters.filter_map { |type, name| name if type == :keyreq }.to_set

          # Extract positional parameters
          sig.arg_types.each do |param_name, param_type|
            param_name_str = param_name.to_s
            type_str = param_type.to_s
            parameters << create_param(param_name_str, type: type_str)
          end

          # Extract keyword parameters
          sig.kwarg_types.each do |param_name, param_type|
            param_name_str = param_name.to_s
            type_str = param_type.to_s

            param = if required_params.include?(param_name)
                      create_kw_param(param_name_str, type: type_str)
                    else
                      # Use '_' as placeholder default for optional keyword parameters
                      create_kw_opt_param(param_name_str, type: type_str, default: '_')
                    end
            parameters << param
          end

          parameters
        rescue StandardError
          # If we can't extract from signature, return empty array to fall back to method extraction
          []
        end
        # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity

        # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity
        def extract_parameters_from_method(component)
          initialize_method = component.instance_method(:initialize)
          parameters = []

          initialize_method.parameters.each do |param_type, param_name|
            # Skip parameters with nil or empty names, or Sorbet-generated parameters
            next if param_name.nil? || param_name.to_s.empty?
            next if param_name == :** # Skip anonymous keyrest from Sorbet

            param_name_str = param_name.to_s
            type = 'T.untyped'

            case param_type
            when :req, :opt
              # Both required and optional positional params are treated the same in signatures
              parameters << create_param(param_name_str, type: type)
            when :rest
              # Skip Sorbet's synthetic *args parameter
              next if param_name == :args && param_name_str == 'args'

              parameters << create_rest_param(param_name_str, type: type)
            when :keyreq
              # Required keyword parameter
              parameters << create_kw_param(param_name_str, type: type)
            when :key
              # Optional keyword parameter - use '_' as placeholder default
              parameters << create_kw_opt_param(param_name_str, type: type, default: '_')
            when :keyrest
              # Skip Sorbet's synthetic **kwargs parameter
              next if param_name == :** || param_name_str == '**'

              parameters << create_kw_rest_param(param_name_str, type: type)
            when :block
              # Skip block parameters as we add our own block param
              next
            end
          end

          # If no parameters were extracted (empty or Sorbet-wrapped initialize), use defaults
          parameters.empty? ? default_parameters : parameters
        end
        # rubocop:enable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/PerceivedComplexity

        def default_parameters
          [
            create_rest_param('args', type: 'T.untyped'),
            create_kw_rest_param('kwargs', type: 'T.untyped')
          ]
        end
      end
    end
  end
end
