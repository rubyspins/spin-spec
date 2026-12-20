# frozen_string_literal: true

module SpinSpec
  @roots = []
  @stack = []
  @before_suite = []
  @after_suite = []
  @shared = {}

  class << self
    attr_reader :roots, :stack
  end

  def self.current_group
    @stack.last
  end

  # Defines a group, runs its block to collect what it holds, and answers it.
  def self.describe(description, &block)
    add_group(description.to_s, block.source_location[1], block)
  end

  # A group that starts on line (0: no line of the spec file picks it).
  def self.add_group(description, line, block)
    group = Group.new(description, current_group, line)
    (current_group ? current_group.children : @roots) << group
    @stack.push(group)
    begin
      block.call
    ensure
      @stack.pop
    end
    group
  end

  # Keeps the block of `shared_context` or `shared_examples` under name.
  def self.share(name, block)
    @shared[name] = block
  end

  # Runs the shared block named name in the current group, as if written there.
  def self.include_shared(name)
    block = @shared[name]
    raise ArgumentError, "no shared context or examples named #{name.inspect}" unless block

    block.call
  end

  # A block to run once before the first example (when any runs).
  def self.before_suite(&block)
    @before_suite << block
  end

  # A block to run once after the last example. One added while the
  # examples run, as from inside an example, runs too.
  def self.after_suite(&block)
    @after_suite << block
  end

  # What `before(scope)` and `after(scope)` add, kind being :before or :after.
  def self.add_hook(kind, scope, block)
    case scope
    when :each, :example
      kind == :before ? current_group.add_before(block) : current_group.add_after(block)
    when :all, :context
      kind == :before ? current_group.add_before_all(block) : current_group.add_after_all(block)
    when :suite
      kind == :before ? @before_suite << block : @after_suite << block
    else
      raise ArgumentError, "unknown hook scope #{scope.inspect}"
    end
  end

  # Runs every group defined so far with the options in argv (Options),
  # prints the report, and answers the exit status: 0 when no example
  # failed (pending ones do not) and no hook outside examples raised, 1 otherwise.
  def self.run(out = $stdout, argv = [])
    runner = Runner.new(out, Options.parse(argv))
    runner.run(@roots, @before_suite, @after_suite)
  end

  class Runner
    def initialize(out, options)
      @out = out
      @options = options
      @shuffler = options.random? ? Shuffler.new(options.seed) : nil
      @count = 0
      @failures = []
      @pending = []
      @errors = []
    end

    # Suite hooks run only when some example does. after_suite is read at
    # the end, so a hook added to it while the examples run runs too.
    def run(roots, before_suite = [], after_suite = [])
      @out.puts "Run options: #{@options.description}" if @options.filtered?
      if @options.random?
        @out.puts "Randomized with seed #{@options.seed}"
      end
      @out.puts if @options.filtered? || @options.random?
      if roots.any? { |group| selected?(group) }
        if run_hooks(before_suite, "before(:suite)")
          ordered(roots).each { |group| run_group(group, nil, nil) if selected?(group) }
        end
        run_hooks(after_suite, "after(:suite)")
      end
      report
    end

    # state is the Example whose instance variables, set by before(:all)
    # hooks around group, each example starts with. error is the failure of
    # such a hook: then no example of group runs and each fails with it.
    def run_group(group, state, error)
      @out.puts "#{"  " * group.depth}#{group.description}"
      unless group.before_alls.empty? || error
        state = new_example(group, state)
        error = run_all_hooks(state, group.before_alls)
      end
      ordered(group.examples).each do |description, block, line, pending|
        run_example(group, description, block, pending, state, error) if @options.run?(group, line, "#{group.full_description} #{description}")
      end
      ordered(group.children).each { |child| run_group(child, state, error) if selected?(child) }
      return if group.after_alls.empty?

      after_error = run_all_hooks(new_example(group, state), group.after_alls)
      @errors << ["after(:all) of #{group.full_description}", after_error] if after_error
    end

    # Whether any example of group, or of a group in it, runs.
    def selected?(group)
      group.examples.any? { |description, _block, line| @options.run?(group, line, "#{group.full_description} #{description}") } ||
        group.children.any? { |child| selected?(child) }
    end

    def report
      list("Pending: (Failures listed here are expected and do not affect your suite's status)", @pending, "# ")
      list("Errors outside examples:", @errors, "")
      list("Failures:", @failures, "")
      @out.puts
      @out.puts "All examples were filtered out" if @count.zero? && @options.filtered?
      summary = "#{plural(@count, "example")}, #{plural(@failures.size, "failure")}"
      summary += ", #{@pending.size} pending" unless @pending.empty?
      summary += ", #{plural(@errors.size, "error")} occurred outside of examples" unless @errors.empty?
      @out.puts summary
      if @options.random?
        @out.puts
        @out.puts "Randomized with seed #{@options.seed}"
      end
      @failures.empty? && @errors.empty? ? 0 : 1
    end

    private

    # Prints title and each [name, message] of items, numbered.
    def list(title, items, prefix)
      return if items.empty?

      @out.puts
      @out.puts title
      items.each_with_index do |(name, message), i|
        @out.puts
        @out.puts "  #{i + 1}) #{name}"
        message.each_line { |line| @out.puts "     #{prefix}#{line.chomp}" }
      end
    end

    # Calls each block of a suite hook; an error stops them and is reported
    # as name. Answers whether none raised.
    def run_hooks(hooks, name)
      hooks.each(&:call)
      true
    rescue StandardError, ScriptError => e
      @errors << [name, failure_text(e)]
      false
    end

    # Runs hooks on example, answering the failure text of the first that
    # raises, or nil.
    def run_all_hooks(example, hooks)
      hooks.each { |hook| example.instance_exec(&hook) }
      nil
    rescue StandardError, ScriptError => e
      failure_text(e)
    end

    # An Example of group that starts with the instance variables of state.
    def new_example(group, state)
      example = Example.new(group)
      example.__take_ivars(state) if state
      example
    end

    def ordered(items)
      @shuffler ? @shuffler.shuffle(items) : items
    end

    # pending: why the example does not run; error: the failure of a
    # before(:all) hook around it. Either way it does not run.
    def run_example(group, description, block, pending, state, error)
      @count += 1
      message = error
      skipped = error ? nil : pending
      unless message || skipped
        example = new_example(group, state)
        begin
          group.before_hooks.each { |hook| example.instance_exec(&hook) }
          example.instance_exec(&block)
        rescue Skipped => e
          skipped = e.message
        rescue StandardError, ScriptError => e
          message = failure_text(e)
        end
        group.after_hooks.each do |hook|
          example.instance_exec(&hook)
        rescue StandardError, ScriptError => e
          message ||= failure_text(e)
        end
      end
      indent = "  " * (group.depth + 1)
      if message
        @failures << ["#{group.full_description} #{description}", message]
        @out.puts "#{indent}#{description} (FAILED - #{@failures.size})"
      elsif skipped
        @pending << ["#{group.full_description} #{description}", skipped]
        @out.puts "#{indent}#{description} (PENDING: #{skipped})"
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
