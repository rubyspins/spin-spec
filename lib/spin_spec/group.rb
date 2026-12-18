# frozen_string_literal: true

module SpinSpec
  # One `describe` or `context` block: its examples and nested groups.
  class Group
    attr_reader :description, :parent, :children, :examples

    def initialize(description, parent)
      @description = description
      @parent = parent
      @children = []
      @examples = []
    end

    def full_description
      parent ? "#{parent.full_description} #{description}" : description
    end

    def depth
      parent ? parent.depth + 1 : 0
    end

    def add_example(description, block)
      @examples << [description, block]
    end
  end
end
