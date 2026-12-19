# frozen_string_literal: true

# The top-level DSL, as RSpec's `expose_dsl_globally` gives it.

def describe(description, &block)
  SpinSpec.describe(description, &block)
end

def context(description, &block)
  SpinSpec.describe(description, &block)
end

def it(description, &block)
  SpinSpec.current_group.add_example(description, block)
end

def specify(description, &block)
  SpinSpec.current_group.add_example(description, block)
end

def before(&block)
  SpinSpec.current_group.add_before(block)
end

def after(&block)
  SpinSpec.current_group.add_after(block)
end

def let(name, &block)
  SpinSpec.current_group.add_let(name, block)
end

def let!(name, &block)
  SpinSpec.current_group.add_let(name, block)
  SpinSpec.current_group.add_before(proc { __let_value(name) })
end

def subject(&block)
  SpinSpec.current_group.add_let(:subject, block)
end
