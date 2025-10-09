# tapioca-phlex

A [Tapioca](https://github.com/Shopify/tapioca) DSL compiler for [Phlex::Kit](https://www.phlex.fun/) helpers. Automatically generates [Sorbet](https://sorbet.org/) RBI (Ruby Interface) files for helper methods created when a `Phlex::Kit` module is included.

## Why?

When you include a `Phlex::Kit` module, Phlex automatically creates helper methods for each component class in that module. For example:

```ruby
module Components
  extend Phlex::Kit

  class Button < Phlex::HTML
    # ...
  end
end

class MyView < Phlex::HTML
  include Components

  def view_template
    Button() { "Click me" }  # Helper method created by Phlex::Kit
  end
end
```

Without this gem, Sorbet doesn't know about the `Button()` helper method, leading to type-checking errors. This gem solves that by generating the appropriate RBI files.

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'tapioca-phlex', require: false
```

Then execute:

```bash
bundle install
```

## Usage

After installing the gem, regenerate your RBI files:

```bash
bundle exec tapioca dsl
```

This will generate RBI files in `sorbet/rbi/dsl/` for any modules that extend `Phlex::Kit`, creating signatures for all helper methods.

### Example

Given this Phlex::Kit module:

```ruby
module Components
  extend Phlex::Kit

  class Button < Phlex::HTML
    def initialize(variant: :primary)
      @variant = variant
    end

    def view_template(&block)
      button(class: "btn-#{@variant}", &block)
    end
  end

  class Card < Phlex::HTML
    def view_template(&block)
      div(class: "card", &block)
    end
  end
end
```

The compiler will generate an RBI file with signatures like:

```ruby
module Components
  sig { params(args: T.untyped, kwargs: T.untyped, block: T.untyped).void }
  def Button(*args, **kwargs, &block); end

  sig { params(args: T.untyped, kwargs: T.untyped, block: T.untyped).void }
  def Card(*args, **kwargs, &block); end
end
```

## Requirements

- Ruby >= 3.1.0
- Tapioca >= 0.17.7
- Phlex >= 2.0
- Sorbet Runtime

## Development

After checking out the repo, run `bundle install` to install dependencies.

### Running Tests

```bash
bundle exec rake test
# or
bundle exec rake spec
```

### Running Linter

```bash
bundle exec rake rubocop
```

Auto-fix violations:

```bash
bundle exec rake rubocop:autocorrect
```

### Running Type Checker

```bash
bundle exec rake typecheck
```

### Running All Checks

```bash
bundle exec rake
```

This runs linting, type checking, and tests.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/jylamont/tapioca-phlex.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
