# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a Ruby gem called `tapioca-phlex` that provides a Tapioca DSL compiler for Phlex::Kit helpers. The gem automatically generates Sorbet RBI (Ruby Interface) files for helper methods created when a Phlex::Kit module is included.

## Architecture

The codebase follows a standard Ruby gem structure with a single DSL compiler:

- **Core Compiler**: `lib/tapioca/dsl/compilers/phlex_kit.rb` - The main DSL compiler that extends `Tapioca::Dsl::Compiler`
  - Detects modules that extend `Phlex::Kit`
  - Generates helper method signatures for Phlex::HTML component classes within those modules
  - Creates proper Sorbet type signatures with `T.untyped` parameters and void return types

The compiler works by:
1. Gathering constants using `gather_constants` to find modules extending `Phlex::Kit`
2. Finding component classes that inherit from `Phlex::HTML` within those modules
3. Generating helper methods named after the component class (e.g., `Button` class → `Button()` helper method)
4. Creating RBI signatures with flexible parameter handling (`*args`, `**kwargs`, `&block`)

## Development Commands

### Testing
- `bundle exec rake test` or `bundle exec rake spec` - Run the test suite
- `bundle exec rake` or `bundle exec rake default` - Run tests and linting together

### Code Quality
- `bundle exec rake rubocop` - Run RuboCop linter
- `bundle exec rake rubocop:autocorrect` - Auto-fix safe RuboCop violations
- `bundle exec rake rubocop:autocorrect_all` - Auto-fix all RuboCop violations (including unsafe)

### Development Setup
- `bundle install` - Install dependencies
- Tests are located in `spec/` and use Minitest with the Tapioca test helpers

## Test Framework

The test suite uses Minitest with a custom `DslSpec` base class that provides:
- Automatic loading of the target compiler class based on test class naming convention
- Integration with Tapioca's DSL compiler test helpers
- Automatic error assertion handling

Test files should inherit from `DslSpec` and follow the naming pattern `*_spec.rb`.

## Key Dependencies

- **tapioca** (>= 0.12) - The core Tapioca library for RBI generation
- **phlex** (>= 2.0) - The component library this compiler supports
- **sorbet-runtime** - Required for Sorbet type annotations