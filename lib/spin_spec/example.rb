# frozen_string_literal: true

module SpinSpec
  # The object every hook and example block of one example runs on.
  class Example
    include Matchers

    def initialize(group)
      @__group = group
    end

    def expect(actual = nil, &block)
      Target.new(block || actual)
    end
  end
end
