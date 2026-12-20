# frozen_string_literal: true

module SpinSpec
  # Raised when an expectation is not met. Any other error in an example
  # counts as a failure too, reported with its class.
  class Failure < StandardError; end

  # Raised by `skip`: the example stops and is reported as pending.
  class Skipped < StandardError; end

  # What `expect(value)` and `expect { block }` answer.
  class Target
    def initialize(actual)
      @actual = actual
    end

    def to(matcher)
      raise Failure, matcher.failure_message(@actual) unless matcher.matches?(@actual)

      true
    end

    def not_to(matcher)
      raise Failure, matcher.negated_failure_message(@actual) if matcher.matches?(@actual)

      true
    end

    def to_not(matcher)
      not_to(matcher)
    end
  end
end
