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

  it("raises out of range") { expect { [].fetch(9) }.to raise_error(IndexError) }
end
```

```
$ ruby -Ilib spec/array_spec.rb       # CRuby
$ spinel -I lib spec/array_spec.rb && ./array_spec   # native
Array
  has a size
  raises out of range
  when pushed
    includes the item

3 examples, 0 failures
```

The process exits 1 when an example fails. `require "spin_spec"` without `/autorun`
gives the DSL alone; call `SpinSpec.run` yourself, which prints the report and answers
the exit status.

## What it has

- `describe`, `context`, `it`, `specify`
- `before` and `after` (each example), inherited by nested groups
- `let`, `let!`, `subject`, `is_expected`
- `expect(value)` and `expect { block }` with `to`, `not_to`, `to_not`
- Matchers: `eq`, `eql`, `equal`, `be(obj)`, `be_nil`, `be_truthy`, `be_falsey`,
  `be_empty`, `be_a`, `be_kind_of`, `be_instance_of`, `include`, `match`,
  `start_with`, `end_with`, `raise_error(Class, message_or_regexp)`

Not yet supported: `RSpec.describe`, `before(:all)`, shared examples, mocks, custom
matchers, dynamic predicate matchers (`be_valid`), example filtering and random order.

## Spinel version

`let` and `subject` need [rubyspins/spinel](https://github.com/rubyspins/spinel) at
SPINEL_FIX_REV or later. Under Spinel they are not yet readable inside a block nested in
an example (`expect { list.fetch(9) }`, `items.map { list }`): assign the value to a
local first. The rest works on the upstream Spinel release too.

## Development

`./bin/verify` runs `test/spin_spec_test.rb` on CRuby and Spinel against
`test/spin_spec_test.expected`, then installs the gem and checks a consumer app on both.

## License

MIT — see [LICENSE](LICENSE).
