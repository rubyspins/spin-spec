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
      def initialize(expected) = @expected = expected
      def matches?(actual) = actual == @expected
      def description = "eq #{@expected.inspect}"
    end

    class Eql < Base
      def initialize(expected) = @expected = expected
      def matches?(actual) = actual.eql?(@expected)
      def description = "eql #{@expected.inspect}"
    end

    class Equal < Base
      def initialize(expected) = @expected = expected
      def matches?(actual) = actual.equal?(@expected)
      def description = "be the same object as #{@expected.inspect}"
    end

    class BeNil < Base
      def matches?(actual) = actual.nil?
      def description = "be nil"
    end

    class BeTruthy < Base
      def matches?(actual) = actual ? true : false
      def description = "be truthy"
    end

    class BeFalsey < Base
      def matches?(actual) = actual ? false : true
      def description = "be falsey"
    end

    class BeEmpty < Base
      def matches?(actual) = actual.empty?
      def description = "be empty"
    end

    class BeA < Base
      def initialize(klass) = @klass = klass
      def matches?(actual) = actual.is_a?(@klass)
      def description = "be a kind of #{@klass}"
    end

    class BeInstanceOf < Base
      def initialize(klass) = @klass = klass
      def matches?(actual) = actual.instance_of?(@klass)
      def description = "be an instance of #{@klass}"
    end

    class Include < Base
      def initialize(items) = @items = items
      def matches?(actual) = @items.all? { |item| actual.include?(item) }
      def description = "include #{@items.map(&:inspect).join(", ")}"
    end

    class Match < Base
      def initialize(pattern) = @pattern = pattern
      def matches?(actual) = @pattern.match?(actual)
      def description = "match #{@pattern.inspect}"
    end

    class StartWith < Base
      def initialize(prefix) = @prefix = prefix
      def matches?(actual) = actual.start_with?(@prefix)
      def description = "start with #{@prefix.inspect}"
    end

    class EndWith < Base
      def initialize(suffix) = @suffix = suffix
      def matches?(actual) = actual.end_with?(@suffix)
      def description = "end with #{@suffix.inspect}"
    end

    # For `expect { ... }`: the block raises klass, with a message equal to
    # or matching message when one is given.
    class RaiseError < Base
      def initialize(klass, message)
        @klass = klass
        @message = message
        @raised = nil
      end

      def matches?(block)
        @raised = nil
        begin
          block.call
        rescue StandardError, ScriptError => e
          @raised = e
        end
        return false unless @raised.is_a?(@klass)
        return true if @message.nil?

        @message.is_a?(Regexp) ? @message.match?(@raised.message) : @raised.message == @message
      end

      def description
        @message.nil? ? "raise #{@klass}" : "raise #{@klass} with #{@message.inspect}"
      end

      def failure_message(_block)
        "expected to #{description}, #{@raised ? "got #{@raised.class}: #{@raised.message}" : "but nothing was raised"}"
      end

      def negated_failure_message(_block)
        "expected not to #{description}, got #{@raised.class}: #{@raised.message}"
      end
    end

    # `be_valid` asks `valid?`, `have_key(:a)` asks `has_key?(:a)`
    # (Example#method_missing makes them).
    class Predicate < Base
      def initialize(name, predicate, args)
        @name = name
        @predicate = predicate
        @args = args
      end

      def matches?(actual)
        actual.public_send(@predicate, *@args) ? true : false
      end

      def description
        @args.empty? ? @name.tr("_", " ") : "#{@name.tr("_", " ")} #{@args.map(&:inspect).join(", ")}"
      end
    end

    def eq(expected) = Eq.new(expected)
    def eql(expected) = Eql.new(expected)
    def equal(expected) = Equal.new(expected)
    def be(expected) = Equal.new(expected)
    def be_nil = BeNil.new
    def be_truthy = BeTruthy.new
    def be_falsey = BeFalsey.new
    def be_empty = BeEmpty.new
    def be_a(klass) = BeA.new(klass)
    def be_kind_of(klass) = BeA.new(klass)
    def be_instance_of(klass) = BeInstanceOf.new(klass)
    def include(*items) = Include.new(items)
    def match(pattern) = Match.new(pattern)
    def start_with(prefix) = StartWith.new(prefix)
    def end_with(suffix) = EndWith.new(suffix)
    def raise_error(klass = Exception, message = nil) = RaiseError.new(klass, message)
  end
end
