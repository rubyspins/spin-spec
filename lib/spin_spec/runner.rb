# frozen_string_literal: true

module SpinSpec
  @roots = []
  @stack = []

  class << self
    attr_reader :roots, :stack
  end

  def self.current_group
    @stack.last
  end

  # Defines a group, runs its block to collect what it holds, and answers it.
  def self.describe(description, &block)
    group = Group.new(description.to_s, current_group)
    (current_group ? current_group.children : @roots) << group
    @stack.push(group)
    begin
      block.call
    ensure
      @stack.pop
    end
    group
  end

  # Runs every group defined so far, prints the report, and answers the exit
  # status: 0 when every example passed, 1 otherwise.
  def self.run(out = $stdout)
    runner = Runner.new(out)
    @roots.each { |group| runner.run_group(group) }
    runner.report
  end

  class Runner
    def initialize(out)
      @out = out
      @count = 0
      @failures = []
    end

    def run_group(group)
      @out.puts "#{"  " * group.depth}#{group.description}"
      group.examples.each { |description, block| run_example(group, description, block) }
      group.children.each { |child| run_group(child) }
    end

    def report
      unless @failures.empty?
        @out.puts
        @out.puts "Failures:"
        @failures.each_with_index do |(name, message), i|
          @out.puts
          @out.puts "  #{i + 1}) #{name}"
          message.each_line { |line| @out.puts "     #{line.chomp}" }
        end
      end
      @out.puts
      @out.puts "#{plural(@count, "example")}, #{plural(@failures.size, "failure")}"
      @failures.empty? ? 0 : 1
    end

    private

    def run_example(group, description, block)
      @count += 1
      message = nil
      example = Example.new(group)
      begin
        group.before_hooks.each { |hook| example.instance_exec(&hook) }
        example.instance_exec(&block)
      rescue StandardError => e
        message = failure_text(e)
      end
      group.after_hooks.each do |hook|
        example.instance_exec(&hook)
      rescue StandardError => e
        message ||= failure_text(e)
      end
      indent = "  " * (group.depth + 1)
      if message
        @failures << ["#{group.full_description} #{description}", message]
        @out.puts "#{indent}#{description} (FAILED - #{@failures.size})"
      else
        @out.puts "#{indent}#{description}"
      end
    end

    def failure_text(error)
      error.is_a?(Failure) ? error.message : "#{error.class}: #{error.message}"
    end

    def plural(n, word)
      n == 1 ? "1 #{word}" : "#{n} #{word}s"
    end
  end
end
