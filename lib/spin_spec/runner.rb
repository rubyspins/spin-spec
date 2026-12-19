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
    group = Group.new(description.to_s, current_group, block.source_location[1])
    (current_group ? current_group.children : @roots) << group
    @stack.push(group)
    begin
      block.call
    ensure
      @stack.pop
    end
    group
  end

  # Runs every group defined so far with the options in argv (Options),
  # prints the report, and answers the exit status: 0 when every example
  # passed, 1 otherwise.
  def self.run(out = $stdout, argv = [])
    runner = Runner.new(out, Options.parse(argv))
    runner.run(@roots)
  end

  class Runner
    def initialize(out, options)
      @out = out
      @options = options
      @shuffler = options.random? ? Shuffler.new(options.seed) : nil
      @count = 0
      @failures = []
    end

    def run(roots)
      @out.puts "Run options: #{@options.description}" if @options.filtered?
      if @options.random?
        @out.puts "Randomized with seed #{@options.seed}"
      end
      @out.puts if @options.filtered? || @options.random?
      ordered(roots).each { |group| run_group(group) if selected?(group) }
      report
    end

    def run_group(group)
      @out.puts "#{"  " * group.depth}#{group.description}"
      ordered(group.examples).each do |description, block, line|
        run_example(group, description, block) if @options.run?(group, line, "#{group.full_description} #{description}")
      end
      ordered(group.children).each { |child| run_group(child) if selected?(child) }
    end

    # Whether any example of group, or of a group in it, runs.
    def selected?(group)
      group.examples.any? { |description, _block, line| @options.run?(group, line, "#{group.full_description} #{description}") } ||
        group.children.any? { |child| selected?(child) }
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
      @out.puts "All examples were filtered out" if @count.zero? && @options.filtered?
      @out.puts "#{plural(@count, "example")}, #{plural(@failures.size, "failure")}"
      if @options.random?
        @out.puts
        @out.puts "Randomized with seed #{@options.seed}"
      end
      @failures.empty? ? 0 : 1
    end

    private

    def ordered(items)
      @shuffler ? @shuffler.shuffle(items) : items
    end

    def run_example(group, description, block)
      @count += 1
      message = nil
      example = Example.new(group)
      begin
        group.before_hooks.each { |hook| example.instance_exec(&hook) }
        example.instance_exec(&block)
      rescue StandardError, ScriptError => e
        message = failure_text(e)
      end
      group.after_hooks.each do |hook|
        example.instance_exec(&hook)
      rescue StandardError, ScriptError => e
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
