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

    it("runs outer then inner") { expect(@log).to eq(%w[outer inner]) }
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

describe "matchers" do
  it("eql") { expect(1).to eql(1) }
  it("eql fails on purpose") { expect(1).to eql(1.0) }
  it("equal and be") do
    s = +"x"
    expect(s).to equal(s)
    expect(s).not_to be(+"x")
  end
  it("nil, truthy, falsey") do
    expect(nil).to be_nil
    expect(0).to be_truthy
    expect(false).to be_falsey
    expect(1).not_to be_nil
  end
  it("empty") { expect([]).to be_empty }
  it("kinds") do
    expect(1).to be_a(Integer)
    expect(1).to be_kind_of(Numeric)
    expect(1).to be_instance_of(Integer)
    expect(1).not_to be_instance_of(Numeric)
  end
  it("include") do
    expect([1, 2, 3]).to include(2, 3)
    expect("ruby spins").to include("spin")
    expect({ a: 1 }).to include(:a)
  end
  it("include fails on purpose") { expect([1, 2]).to include(2, 4) }
  it("strings") do
    expect("ruby").to match(/ub/)
    expect("ruby").to start_with("ru")
    expect("ruby").to end_with("by")
  end
  it("raise_error") do
    expect { raise ArgumentError, "bad" }.to raise_error(ArgumentError)
    expect { raise ArgumentError, "bad" }.to raise_error(ArgumentError, "bad")
    expect { raise ArgumentError, "bad input" }.to raise_error(ArgumentError, /input/)
    expect { [].fetch(1) }.to raise_error
    expect { 1 }.not_to raise_error
  end
  it("raise_error fails on purpose") { expect { 1 }.to raise_error(KeyError) }
  it("raise_error wrong class on purpose") { expect { raise "x" }.to raise_error(KeyError) }
  it("contain_exactly and match_array") do
    expect([3, 1, 2, 1]).to contain_exactly(1, 1, 2, 3)
    expect([1, 2]).not_to contain_exactly(1, 2, 2)
    expect([1, 2, 3]).not_to contain_exactly(1, 2)
    expect(%w[b a]).to match_array(%w[a b])
  end
  it("contain_exactly fails on purpose") { expect([1, 2]).to contain_exactly(2, 3) }
  it("satisfy") do
    expect(4).to satisfy { |n| n.even? }
    expect(3).not_to satisfy("be even") { |n| n.even? }
  end
  it("satisfy fails on purpose") { expect(3).to satisfy("be even") { |n| n.even? } }
  it("have_attributes") do
    expect(Point.new(1, 2)).to have_attributes(x: 1, y: 2)
    expect(Point.new(1, 2)).to have_attributes(y: be_between(1, 3))
    expect(Point.new(1, 2)).not_to have_attributes(x: 2)
  end
  it("have_attributes fails on purpose") { expect(Point.new(1, 2)).to have_attributes(x: 1, y: 5) }
  it("be_between") do
    expect(5).to be_between(1, 5)
    expect(0).not_to be_between(1, 5)
  end
  it("be_within") do
    expect(617.5).to be_within(2).of(618)
    expect(615).not_to be_within(2).of(618)
  end
  it("be_within fails on purpose") { expect(10).to be_within(1).of(5) }
  it("be with an operator") do
    expect(1).to be > 0
    expect(1).to be >= 1
    expect(1).to be < 2
    expect(2).to be <= 2
    expect(1).not_to be > 1
  end
  it("be with an operator fails on purpose") { expect(0).to be > 0 }
  it("a message replaces the failure message, on purpose") { expect("500").to eq("200"), "GET / failed" }
  it("a message for not_to, on purpose") { expect("500").not_to eq("500"), "server error" }
end

describe "let" do
  let(:list) { [1, 2, 3] }
  let(:total) { list.sum }

  it("reads a let") { expect(list.size).to eq(3) }
  it("reads a let from a let") { expect(total).to eq(6) }
  it("memoizes per example") do
    list << 4
    expect(list).to equal(list)
    expect(list.size).to eq(4)
  end
  it("starts fresh") { expect(list.size).to eq(3) }
  it("reads a let in a nested block") { expect([0].map { list.first }).to eq([1]) }
  it("reads a let in an expect block") { expect { list.fetch(9) }.to raise_error(IndexError) }

  context "overridden" do
    let(:list) { [10] }

    it("uses the inner let") { expect(total).to eq(10) }
  end

  context "let!" do
    let!(:stamp) do
      $let_bang << "made"
      1
    end

    it("runs before the example") { expect($let_bang).to eq(["made"]) }
  end

  context "subject" do
    subject { "spin" }

    it("reads subject") { expect(subject).to eq("spin") }
    it("is_expected") { is_expected.to start_with("sp") }
  end

  it("unknown name fails on purpose") { nope }
end

class Point
  attr_reader :x, :y

  def initialize(x, y)
    @x = x
    @y = y
  end

  def inspect = "#<Point #{@x},#{@y}>"
end

class Account
  def initialize(balance) = @balance = balance
  def valid? = @balance >= 0
  def has_funds?(amount) = @balance >= amount
  def inspect = "#<Account #{@balance}>"
end

describe "predicate matchers" do
  let(:account) { Account.new(10) }

  it("be_x") { expect(account).to be_valid }
  it("be_x negated") { expect(Account.new(-1)).not_to be_valid }
  it("have_x with arguments") { expect(account).to have_funds(5) }
  it("in a nested block") { expect([account].map { be_valid.matches?(account) }).to eq([true]) }
  it("fails on purpose") { expect(account).to have_funds(50) }
  it("unknown predicate fails on purpose") { expect(account).to be_closed }
end

describe "describe in describe" do
  describe "inner" do
    it("expects in a loop") do
      [1, 2].each { |n| expect { raise ArgumentError, "n#{n}" }.to raise_error(ArgumentError, "n#{n}") }
    end
  end
end

describe "script errors" do
  it("fail on purpose, and the run goes on") { raise NotImplementedError, "todo" }
  it("raise_error") { expect { raise NotImplementedError, "todo" }.to raise_error(NotImplementedError) }
  it("not_to raise_error fails on purpose") { expect { raise NotImplementedError, "todo" }.not_to raise_error }
end

# Included at the top level: Spinel ignores `include` inside a describe block. Its
# methods see the example's lets and instance variables (a def in a group body does
# only on CRuby).
module Greeting
  def greet(name) = "hello #{name}"
  def greet_lobby = greet(lobby)
  def greet_guest = greet(@guest)
end
include Greeting

describe "helpers" do
  def path_of(room) = "/rooms/#{room}"
  def message_path(room, id) = "#{path_of(room)}/messages/#{id}"

  let(:lobby) { path_of(2) }

  it("calls a def of its group") { expect(path_of(1)).to eq("/rooms/1") }
  it("from a let") { expect(lobby).to eq("/rooms/2") }
  it("a def calling a def") { expect(message_path(1, 9)).to eq("/rooms/1/messages/9") }
  it("an included module") { expect(greet("spin")).to eq("hello spin") }
  it("an included module reading a let") { expect(greet_lobby).to eq("hello /rooms/2") }
  it("an included module reading an instance variable") do
    @guest = "jz"
    expect(greet_guest).to eq("hello jz")
  end

  context "nested" do
    before { @path = path_of(3) }

    it("from a hook and a nested group") { expect([@path, path_of(4)]).to eq(["/rooms/3", "/rooms/4"]) }
  end
end

shared_context "signed in" do
  let(:user) { "david" }
  before { @cookie = "#{cookie_name}=#{user}" }
  def cookie_name = "session"
end

shared_examples "a list" do
  it("has a size") { expect(list.size).to eq(list.length) }
  it("can be empty") { expect(list.take(0)).to be_empty }
end

describe "shared" do
  include_context "signed in"

  it("takes in lets and hooks") { expect(@cookie).to eq("session=david") }
  it("and helpers") { expect(cookie_name).to eq("session") }

  context "overriding a let" do
    let(:user) { "jason" }

    it("uses the inner let") { expect(@cookie).to eq("session=jason") }
  end

  context "an Array" do
    let(:list) { [1, 2] }

    it_behaves_like "a list"
  end

  context "a String's chars" do
    let(:list) { "ab".chars }

    include_examples "a list"
  end

  it("refuses an unknown name") { expect { include_context "nope" }.to raise_error(ArgumentError, 'no shared context or examples named "nope"') }
end

before(:suite) { $suite_log << "before suite" }
after(:suite) { $suite_log << "after suite #{$suite_log.size}" }
SpinSpec.after_suite { $suite_log << "after suite, added at load" }

describe "all hooks" do
  before(:all) do
    @port = 3000
    $suite_log << "before all"
  end
  after(:all) { $suite_log << "after all #{@port}" }
  before { @port += 1 }

  it("sees what before(:all) set") { expect(@port).to eq(3001) }
  it("starts from it again") { expect(@port).to eq(3001) }
  it("adds an after(:suite) while running") do
    SpinSpec.after_suite { $suite_log << "after suite, added while running" }
    expect($suite_log).to eq(["before suite", "before all"])
  end

  context "nested" do
    before(:context) { @host = "localhost" }

    it("sees both") { expect([@host, @port]).to eq(["localhost", 3001]) }
  end

  context "failing before(:all)" do
    before(:all) { raise ArgumentError, "no server" }
    after(:all) { $suite_log << "after all runs anyway" }

    it("fails every example on purpose") { expect(1).to eq(1) }

    context "nested" do
      it("too") { expect(1).to eq(1) }
    end
  end

  context "failing after(:all)" do
    after(:all) { raise "stop failed" }

    it("passes, and the error is reported apart") { expect(1).to eq(1) }
  end
end

describe "pending" do
  after { $hook_log << "after skip" }

  it "has no block yet"
  xit("is skipped with xit") { expect(1).to eq(2) }
  it("skips with a reason") do
    skip "needs the native binary" if 1 > 0
    expect(1).to eq(2)
  end
  it("skips without one") { skip }
  it("still fails on purpose when a hook fails after skip") do
    $fail_after_skip = true
    skip "later"
  end
  after { raise "teardown" if $fail_after_skip }
end

describe "second root" do
  it("runs") { expect("a" * 2).to_not eq("a") }
end

$hook_log = []
$let_bang = []
$suite_log = []
$fail_after_skip = false
puts "status=#{SpinSpec.run}"
puts "after hooks: #{$hook_log.join(", ")}"
puts "suite hooks: #{$suite_log.join(", ")}"

puts
puts "shuffle 42: #{SpinSpec::Shuffler.new(42).shuffle((1..10).to_a).inspect}"
puts "shuffle 7: #{SpinSpec::Shuffler.new(7).shuffle(%w[a b c d e]).inspect}"
puts "options: #{SpinSpec::Options.parse(["--seed", "5"]).seed}"
begin
  SpinSpec::Options.parse(["--bogus"])
rescue ArgumentError => e
  puts "bad option: #{e.message}"
end
begin
  before(:bogus) { 1 }
rescue ArgumentError => e
  puts "bad scope: #{e.message}"
end
puts "filters: #{SpinSpec::Options.parse(["--line", "3", "-e", "let", "--example", "x"]).description}"
