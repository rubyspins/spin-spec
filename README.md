# spin-spec

RSpec-style `describe` / `it` specs that run on CRuby and compile to a native binary
with [Spinel](https://github.com/matz/spinel). No dependencies.

```ruby
require "spin_spec/autorun"

describe Array do
  let(:list) { [1, 2, 3] }
  before { @log = [] }

  it("has a size") { expect(list.size).to eq(3) }

  context "when pushed" do
    before { list << 4 }

    it("includes the item") { expect(list).to include(4) }
  end

  it("raises out of range") { expect { list.fetch(9) }.to raise_error(IndexError) }
end
```

```
$ bundle add spin-spec
$ bundle exec ruby spec/array_spec.rb                                # CRuby
$ spinel -I "$(bundle show spin-spec)/lib" spec/array_spec.rb -o array_spec && ./array_spec   # native
Array
  has a size
  raises out of range
  when pushed
    includes the item

3 examples, 0 failures
```

Options go after the program (`./array_spec --seed 42`):

```
--order rand          shuffle groups and examples
--seed N              shuffle with seed N: the same order on CRuby and Spinel
--line N              only the example, or group, whose block starts on line N
-e, --example TEXT    only examples whose full description contains TEXT
```

The process exits 1 when an example fails or a `before(:suite)`, `after(:suite)` or
`after(:all)` hook raises; pending examples do not fail it. `require "spin_spec"` without `/autorun`
gives the DSL alone; call `SpinSpec.run($stdout, ARGV)` yourself, which prints the
report and answers the exit status.

## What it has

- `describe`, `context`, `it`, `specify`
- `before` and `after` (each example), inherited by nested groups
- `before(:all)` and `after(:all)` (or `:context`): once around a group; examples start
  with the instance variables `before(:all)` set. When it raises, the group's examples fail
  with its error. `after(:all)` always runs.
- `before(:suite)` and `after(:suite)`, or `SpinSpec.before_suite { }` and
  `SpinSpec.after_suite { }`: once around the run, only if an example runs. An
  `after_suite` added while the examples run (say, by the example that started a server)
  runs too.
- `let`, `let!`, `subject`, `is_expected`
- Pending: `it` without a block, `xit`, and `skip "reason"` inside an example, which stops
  it (its `after` hooks still run). The report lists them and counts them apart; they do
  not fail the run.
- `shared_context`/`include_context` and `shared_examples`/`include_examples`/`it_behaves_like`
  (without arguments): lets, hooks, helpers and examples written once, taken in by name.
- Helpers: write them in a module and `include` it at the top of the file; its methods see
  the example's lets, instance variables and `expect`. A `def` in a group body also works,
  from its examples, hooks, lets and nested groups, but under Spinel its self is the file's
  main object: it reads only its arguments. Both land on Object, so every group sees them.
- `expect(value)` and `expect { block }` with `to`, `not_to`, `to_not`, and an optional
  message that replaces the failure message: `expect(res.code).to eq("200"), res.body`
- Matchers: `eq`, `eql`, `equal`, `be(obj)`, `be_nil`, `be_truthy`, `be_falsey`,
  `be_empty`, `be_a`, `be_kind_of`, `be_instance_of`, `include`, `match`,
  `start_with`, `end_with`, `raise_error(Class, message_or_regexp)`, `contain_exactly`,
  `match_array`, `satisfy { |x| }`, `have_attributes(name: value)`, `be_between(min, max)`,
  `be_within(delta).of(x)`, and `be >`, `be >=`, `be <`, `be <=`. Under Spinel,
  `have_attributes` has the same limit as predicate matchers below.
- Predicate matchers: `be_valid` asks `valid?`, `have_key(:a)` asks `has_key?(:a)`.
  Under Spinel the predicate's name must appear somewhere in the program (a `def
  valid?`, a call): a builtin one used nowhere else, such as `be_positive`, raises
  NoMethodError there, so write `expect(n.positive?).to be_truthy`.

Not yet supported: `RSpec.describe`, `around`, `xdescribe`, `pending` (the RSpec one that
expects a failure), arguments to shared examples, mocks, custom matchers, and under Spinel
`include SomeModule` inside a group, which Spinel ignores: write it at the top of the file.

## Spinel version

Native specs need [Spinel 2026.12.22.1](https://github.com/matz/spinel/releases/tag/2026.12.22.1) or later.
On that release some helper methods called from examples fail with `NoMethodError` or
`ArgumentError`. The next release fixes it: until then build with Spinel `master`.

## Types

The gem ships RBS signatures for the DSL and the matchers in `sig/spin_spec.rbs`. Spinel can
build with them too: `--rbs "$(bundle show spin-spec)/sig" --strict-rbs`.

## Development

`./bin/verify` runs `test/spin_spec_test.rb` on CRuby and Spinel against
`test/spin_spec_test.expected`, checks the signatures (`gem install rbs`), then installs the
gem and checks a consumer app on both.
`./bin/spec` runs spin-spec's own specs in `spec/`, written with spin-spec, on both.

## License

MIT — see [LICENSE](LICENSE).
