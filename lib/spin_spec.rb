# frozen_string_literal: true

module SpinSpec
  VERSION = "0.2.0"

  @init_count = (@init_count || 0) + 1

  def self.init_count
    @init_count
  end
end

require_relative "spin_spec/options"
require_relative "spin_spec/expectation"
require_relative "spin_spec/matchers"
require_relative "spin_spec/example"
require_relative "spin_spec/group"
require_relative "spin_spec/runner"
require_relative "spin_spec/dsl"
