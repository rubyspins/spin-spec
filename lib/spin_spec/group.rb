# frozen_string_literal: true

module SpinSpec
  # One `describe` or `context` block: its examples and nested groups.
  class Group
    attr_reader :description, :parent, :children, :examples, :line, :before_alls, :after_alls

    def initialize(description, parent, line = 0)
      @description = description
      @parent = parent
      @line = line
      @children = []
      @examples = []
      @befores = []
      @afters = []
      @before_alls = []
      @after_alls = []
      @lets = {}
    end

    def full_description = parent ? "#{parent.full_description} #{description}" : description

    def depth = parent ? parent.depth + 1 : 0

    # An example; pending is why it does not run (nil: it runs). One with
    # no block is pending, and no --line picks it.
    def add_example(description, block, pending = nil)
      @examples << if block
                     [description, block, block.source_location[1], pending]
                   else
                     [description, block, 0, pending || "Not yet implemented"]
                   end
    end

    # Whether this group or a group around it starts on one of lines.
    def at_any_line?(lines) = lines.include?(@line) || (!parent.nil? && parent.at_any_line?(lines))

    def add_before(block) = @befores << block

    def add_after(block) = @afters << block

    def add_before_all(block) = @before_alls << block

    def add_after_all(block) = @after_alls << block

    def add_let(name, block) = @lets[name] = block

    # The block of `let(name)` in this group or the nearest group around it.
    def find_let(name) = @lets[name] || parent&.find_let(name)

    # The before hooks an example runs, outermost group first.
    def before_hooks = parent ? parent.before_hooks + @befores : @befores

    # The after hooks an example runs, innermost group first.
    def after_hooks = parent ? @afters + parent.after_hooks : @afters
  end
end
