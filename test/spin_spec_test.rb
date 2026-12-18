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

describe "second root" do
  it("runs") { expect("a" * 2).to_not eq("a") }
end

puts "status=#{SpinSpec.run}"
