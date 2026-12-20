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

# An example reported as pending, not run.
def xit(description, &block)
  SpinSpec.current_group.add_example(description, block, "Temporarily skipped with xit")
end

# scope is :each (or :example), :all (or :context) or :suite.
def before(scope = :each, &block)
  SpinSpec.add_hook(:before, scope, block)
end

def after(scope = :each, &block)
  SpinSpec.add_hook(:after, scope, block)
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

# A block of lets, hooks, helpers or examples that groups take in by name.
def shared_context(name, &block)
  SpinSpec.share(name, block)
end

def shared_examples(name, &block)
  SpinSpec.share(name, block)
end

def include_context(name)
  SpinSpec.include_shared(name)
end

def include_examples(name)
  SpinSpec.include_shared(name)
end

# The shared examples named name, in a nested group "behaves like name".
def it_behaves_like(name)
  SpinSpec.add_group("behaves like #{name}", 0, proc { SpinSpec.include_shared(name) })
end
