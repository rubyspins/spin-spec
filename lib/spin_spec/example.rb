# frozen_string_literal: true

module SpinSpec
  # The object every hook and example block of one example runs on.
  # A `let` is read by its name, through method_missing, and is memoized
  # for the example; other `be_x` and `have_x` names make predicate matchers.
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

    # Stops the example and reports it as pending, with reason.
    def skip(reason = "No reason given")
      raise Skipped, reason
    end

    # Copies the instance variables a before(:all) hook set on other.
    def __take_ivars(other)
      other.instance_variables.each do |name|
        instance_variable_set(name, other.instance_variable_get(name)) unless name.to_s.start_with?("@__")
      end
    end

    def __let_value(name)
      return @__lets[name] if @__lets.key?(name)

      block = @__group.find_let(name)
      raise NameError, "no let or subject named #{name}" unless block

      @__lets[name] = instance_exec(&block)
    end

    # A `let` by its name; else `be_x` and `have_x` predicate matchers.
    def method_missing(name, *args)
      return __let_value(name) if args.empty? && @__group.find_let(name)

      predicate = __predicate_of(name.to_s)
      return super unless predicate

      Matchers::Predicate.new(name.to_s, predicate, args)
    end

    def respond_to_missing?(name, include_private = false)
      !@__group.find_let(name).nil? || !__predicate_of(name.to_s).nil? || super
    end

    def __predicate_of(name)
      if name.start_with?("be_") && name.size > 3
        "#{name[3..]}?"
      elsif name.start_with?("have_") && name.size > 5
        "has_#{name[5..]}?"
      end
    end
  end
end
