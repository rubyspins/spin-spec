# frozen_string_literal: true

module SpinSpec
  # Command-line options of a spec program:
  #   --order defined|rand   run in the order written (default) or shuffled
  #   --seed N               shuffle with seed N (implies --order rand)
  #   --line N               only the example, or the group, whose block starts on line N
  #   -e, --example TEXT     only the examples whose full description has TEXT
  # Several --line and --example options add up.
  class Options
    attr_reader :seed, :lines, :examples

    def self.parse(argv)
      options = new
      args = argv.dup
      until args.empty?
        arg = args.shift
        case arg
        when "--seed" then options.seed = Integer(value_of(arg, args))
        when "--order" then options.order = value_of(arg, args)
        when "--line" then options.lines << Integer(value_of(arg, args))
        when "-e", "--example" then options.examples << value_of(arg, args)
        else raise ArgumentError, "unknown option #{arg}"
        end
      end
      options
    end

    def self.value_of(option, args)
      raise ArgumentError, "#{option} needs a value" if args.empty?

      args.shift
    end

    def initialize
      @seed = nil
      @lines = []
      @examples = []
    end

    def filtered?
      !@lines.empty? || !@examples.empty?
    end

    # Whether the example of group at line with full description name runs.
    def run?(group, line, name)
      return true unless filtered?

      @examples.any? { |text| name.include?(text) } || @lines.include?(line) || group.at_any_line?(@lines)
    end

    def description
      (@lines.map { |n| "line #{n}" } + @examples.map { |text| "example #{text.inspect}" }).join(", ")
    end

    def seed=(seed)
      raise ArgumentError, "--seed must be 0 or more" if seed.negative?

      @seed = seed
    end

    def order=(order)
      case order
      when "defined" then @seed = nil
      when "rand", "random" then @seed ||= Kernel.rand(100_000)
      else raise ArgumentError, "--order must be defined or rand"
      end
    end

    def random?
      !@seed.nil?
    end
  end

  # A shuffle that gives the same order for a seed on CRuby and on Spinel,
  # whose Random is not CRuby's generator: xorshift32, then Fisher-Yates.
  class Shuffler
    MASK = 0xFFFFFFFF

    def initialize(seed)
      @state = (seed * 2_654_435_761 + 1) & MASK
      @state = 1 if @state.zero?
    end

    def shuffle(items)
      result = items.dup
      i = result.size - 1
      while i > 0
        j = next_int % (i + 1)
        result[i], result[j] = result[j], result[i]
        i -= 1
      end
      result
    end

    private

    def next_int
      x = @state
      x ^= (x << 13) & MASK
      x ^= x >> 17
      x ^= (x << 5) & MASK
      @state = x
    end
  end
end
