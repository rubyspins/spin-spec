# frozen_string_literal: true

# spin-spec tested with itself. Run with bin/spec (CRuby and Spinel).
require_relative "../lib/spin_spec/autorun"

# An out for Runner that keeps the lines it is given.
class Capture
  attr_reader :lines

  def initialize
    @lines = []
  end

  def puts(line = nil)
    @lines << line.to_s
  end
end

# A group of three examples, the second failing, run with argv.
def report_of(argv)
  group = SpinSpec::Group.new("math", nil, 1)
  group.add_example("adds", proc { expect(1 + 1).to eq(2) })
  group.add_example("fails", proc { expect(1).to eq(2) })
  group.add_example("raises", proc { expect { raise KeyError }.to raise_error(KeyError) })
  out = Capture.new
  status = SpinSpec::Runner.new(out, SpinSpec::Options.parse(argv)).run([group])
  [status, out.lines]
end

# A group with an example of each kind of pending and one passing.
def pending_report
  group = SpinSpec::Group.new("todo", nil, 1)
  group.add_example("later", nil)
  group.add_example("skipped", proc { skip "flaky" })
  group.add_example("passes", proc { expect(1).to eq(1) })
  out = Capture.new
  status = SpinSpec::Runner.new(out, SpinSpec::Options.parse([])).run([group])
  [status, out.lines]
end

# A group of one passing example, run with argv and the given suite hooks.
# (Its proc is made here: Spinel cannot run a proc made in a let as an example.)
def suite_report(argv, before_suite, after_suite)
  group = SpinSpec::Group.new("server", nil, 1)
  group.add_example("answers", proc { expect(1).to eq(1) })
  out = Capture.new
  status = SpinSpec::Runner.new(out, SpinSpec::Options.parse(argv)).run([group], before_suite, after_suite)
  [status, out.lines]
end

# The report of a run whose suite hooks log to log.
def logged_report(argv, log)
  suite_report(argv, [proc { log << "before" }], [proc { log << "after" }])
end

# The report of a run whose before(:suite) raises.
def broken_suite_report
  suite_report([], [proc { raise "no port" }], [])
end

describe SpinSpec::Options do
  it("runs in the order written by default") { expect(SpinSpec::Options.parse([]).random?).to be_falsey }
  it("reads a seed") { expect(SpinSpec::Options.parse(["--seed", "12"]).seed).to eq(12) }
  it("picks a seed for --order rand") { expect(SpinSpec::Options.parse(["--order", "rand"]).seed).to be_a(Integer) }
  it("adds up filters") do
    options = SpinSpec::Options.parse(["--line", "4", "-e", "a", "--example", "b"])
    expect(options.lines).to eq([4])
    expect(options.examples).to eq(["a", "b"])
  end
  it("refuses an unknown option") { expect { SpinSpec::Options.parse(["-x"]) }.to raise_error(ArgumentError, "unknown option -x") }
  it("refuses a missing value") { expect { SpinSpec::Options.parse(["--seed"]) }.to raise_error(ArgumentError, /needs a value/) }
  it("refuses a negative seed") { expect { SpinSpec::Options.parse(["--seed", "-1"]) }.to raise_error(ArgumentError) }
end

describe SpinSpec::Shuffler do
  let(:items) { (1..20).to_a }

  it("gives the same order for a seed") { expect(SpinSpec::Shuffler.new(9).shuffle(items)).to eq(SpinSpec::Shuffler.new(9).shuffle(items)) }
  it("keeps every item") { expect(SpinSpec::Shuffler.new(9).shuffle(items).sort).to eq(items) }
  it("changes the order") { expect(SpinSpec::Shuffler.new(9).shuffle(items)).not_to eq(items) }
  it("leaves its argument alone") do
    SpinSpec::Shuffler.new(3).shuffle(items)
    expect(items).to eq((1..20).to_a)
  end
end

describe SpinSpec::Matchers do
  it("eq explains a failure") { expect(eq(2).failure_message(1)).to eq("expected 1 to eq 2") }
  it("include explains a negated failure") do
    expect(include(1).negated_failure_message([1])).to eq("expected [1] not to include 1")
  end
  it("raise_error tells what was raised") do
    matcher = raise_error(KeyError)
    matcher.matches?(proc { raise ArgumentError, "no" })
    expect(matcher.failure_message(nil)).to eq("expected to raise KeyError, got ArgumentError: no")
  end
  it("contain_exactly counts repeats") { expect(contain_exactly(1, 1).matches?([1])).to be_falsey }
  it("be_within needs of") { expect { be_within(1).matches?(1) }.to raise_error(ArgumentError, "be_within needs .of(expected)") }
  it("be_between explains a failure") { expect(be_between(1, 2).failure_message(3)).to eq("expected 3 to be between 1 and 2 (inclusive)") }
  it("a comparison explains a failure") { expect((be < 1).failure_message(3)).to eq("expected 3 to be < 1") }
  it("a message replaces the failure message") do
    expect { expect(1).to eq(2), "one is not two" }.to raise_error(SpinSpec::Failure, "one is not two")
  end
  it("a predicate matcher asks the predicate") { expect([1].frozen?).to eq(be_frozen.matches?([1])) }
end

describe SpinSpec::Runner do
  context "in the order written" do
    let(:report) { report_of([]) }

    it("answers 1 when an example fails") { expect(report[0]).to eq(1) }
    it("prints each example") { expect(report[1][0..3]).to eq(["math", "  adds", "  fails (FAILED - 1)", "  raises"]) }
    it("explains the failure") { expect(report[1]).to include("  1) math fails", "     expected 1 to eq 2") }
    it("counts") { expect(report[1].last).to eq("3 examples, 1 failure") }
  end

  context "with a seed" do
    it("prints the seed first and last") do
      lines = report_of(["--seed", "4"])[1]
      expect(lines.first).to eq("Randomized with seed 4")
      expect(lines.last).to eq("Randomized with seed 4")
    end
    it("runs every example") { expect(report_of(["--seed", "4"])[1]).to include("  adds", "  raises") }
  end

  context "with pending examples" do
    let(:report) { pending_report }

    it("answers 0") { expect(report[0]).to eq(0) }
    it("marks them") { expect(report[1][1..2]).to eq(["  later (PENDING: Not yet implemented)", "  skipped (PENDING: flaky)"]) }
    it("lists them") { expect(report[1]).to include("  1) todo later", "     # Not yet implemented", "  2) todo skipped", "     # flaky") }
    it("counts them") { expect(report[1].last).to eq("3 examples, 0 failures, 2 pending") }
  end

  context "with suite hooks" do
    let(:log) { [] }

    it("runs them around the examples") do
      expect(logged_report([], log)[0]).to eq(0)
      expect(log).to eq(["before", "after"])
    end
    it("skips them when no example runs") do
      logged_report(["-e", "none"], log)
      expect(log).to eq([])
    end
  end

  context "with a failing before(:suite)" do
    let(:report) { broken_suite_report }

    it("runs no example and answers 1") do
      expect(report[0]).to eq(1)
      expect(report[1]).not_to include("server")
    end
    it("reports the error") do
      expect(report[1]).to include("  1) before(:suite)", "     RuntimeError: no port")
      expect(report[1].last).to eq("0 examples, 0 failures, 1 error occurred outside of examples")
    end
  end

  context "filtered" do
    it("runs the examples a name picks") do
      status, lines = report_of(["-e", "adds"])
      expect(status).to eq(0)
      expect(lines).to include("  adds", "1 example, 0 failures")
    end
    it("says when nothing is left") { expect(report_of(["-e", "none"])[1]).to include("All examples were filtered out") }
  end
end

describe "a group's helpers" do
  def doubled(n) = n * 2

  let(:four) { doubled(2) }

  it("reach its examples and lets") { expect([doubled(1), four]).to eq([2, 4]) }

  context "nested" do
    it("reach nested groups") { expect(doubled(3)).to eq(6) }
  end
end

shared_examples "a counter" do
  it("starts at zero") { expect(counter.size).to eq(0) }
end

describe "shared examples" do
  let(:counter) { [] }

  it_behaves_like "a counter"
  include_examples "a counter"
end
