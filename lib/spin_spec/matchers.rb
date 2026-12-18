# frozen_string_literal: true

module SpinSpec
  # Matchers answer matches?(actual) and the two failure messages.
  module Matchers
    class Base
      def failure_message(actual)
        "expected #{actual.inspect} to #{description}"
      end

      def negated_failure_message(actual)
        "expected #{actual.inspect} not to #{description}"
      end
    end

    class Eq < Base
      def initialize(expected)
        @expected = expected
      end

      def matches?(actual)
        actual == @expected
      end

      def description
        "eq #{@expected.inspect}"
      end
    end

    def eq(expected)
      Eq.new(expected)
    end
  end
end
