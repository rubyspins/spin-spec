# frozen_string_literal: true

module SpinSpec
  # The object every hook and example block of one example runs on.
  # A `let` is read by its name, through method_missing, and is memoized
  # for the example.
  class Example
    include Matchers

    def initialize(group)
      @__group = group
      @__lets = {}
    end

    def expect(actual = nil, &block)
      Target.new(block || actual)
    end

    def subject
      __let_value(:subject)
    end

    def is_expected
      Target.new(subject)
    end

    def __let_value(name)
      return @__lets[name] if @__lets.key?(name)

      block = @__group.find_let(name)
      raise NameError, "no let or subject named #{name}" unless block

      @__lets[name] = instance_exec(&block)
    end

    def method_missing(name, *args)
      return super unless args.empty? && @__group.find_let(name)

      __let_value(name)
    end

    def respond_to_missing?(name, include_private = false)
      !@__group.find_let(name).nil? || super
    end
  end
end
