# frozen_string_literal: true

require "spin_spec"

puts "version=#{SpinSpec::VERSION}"
puts "init_count=#{SpinSpec.init_count}"
puts

describe Array do
  it("adds") { expect([1, 2] + [3]).to eq([1, 2, 3]) }
  it("fails on purpose") { expect([1, 2].size).to eq(3) }

  context "when empty" do
    specify("has no first") { expect([].first).to eq(nil) }
    it("negates") { expect([]).not_to eq([1]) }
    it("raises on purpose") { [].fetch(1) }
  end
end

describe "hooks" do
  before { @log = ["outer"] }
  after { $hook_log << "after outer" }

  it("sees the outer before") { expect(@log).to eq(["outer"]) }

  context "nested" do
    before { @log << "inner" }
    after { $hook_log << "after inner" }

    it("runs outer then inner") { expect(@log).to eq(["outer", "inner"]) }
  end

  context "failing hook" do
    before { raise ArgumentError, "bad setup" }

    it("is reported") { expect(1).to eq(1) }
  end

  context "failing after" do
    after { raise "bad teardown" }

    it("is reported") { expect(1).to eq(1) }
  end
end

describe "second root" do
  it("runs") { expect("a" * 2).to_not eq("a") }
end

$hook_log = []
puts "status=#{SpinSpec.run}"
puts "after hooks: #{$hook_log.join(", ")}"
