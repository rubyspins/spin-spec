# Changelog

## Unreleased

- Needs Ruby 3.4 or later. Ruby 3.2 has reached the end of its life, and 3.3 does in March 2027.

## 0.2.3 (2026-12-31)

- The gem's files have no `# frozen_string_literal: true`: run Ruby with `--enable-frozen-string-literal` to freeze string literals, as Spinel does.

## 0.2.2 (2026-12-28)

- The code is formatted with [spin-lint](https://github.com/rubyspins/spin-lint). The gem's behavior does not change.

## 0.2.1 (2026-12-25)

- Checked with [Spinel 2026.12.22.1](https://github.com/matz/spinel/releases/tag/2026.12.22.1), the official
  release. Native specs no longer need our fork, except some that call helper methods: see the README.
  The gem's behavior does not change.

## 0.2.0 (2026-12-21)

- RBS signatures for the DSL and the matchers in `sig/spin_spec.rbs`, shipped in the gem.
- `before(:all)`/`after(:all)` (also `:context`) once per group, sharing instance variables
  with its examples, and `before(:suite)`/`after(:suite)` with `SpinSpec.before_suite` and
  `SpinSpec.after_suite`. Errors outside examples are reported and fail the run.
- Helpers: the methods of a module included at the top of the file, and a `def` in a group
  body (under Spinel, one that reads only its arguments), are callable from examples, hooks,
  lets and nested groups.
- `shared_context`/`include_context`, `shared_examples`/`include_examples` and
  `it_behaves_like`, without arguments.
- Pending examples: `it` without a block, `xit`, and `skip "reason"` inside an example.
  The report lists and counts them.
- Matchers `contain_exactly`, `match_array`, `satisfy`, `have_attributes`, `be_between`,
  `be_within(delta).of(x)` and `be >`/`>=`/`<`/`<=`, and a custom failure message:
  `expect(x).to eq(y), "message"`.

## 0.1.0 (2026-12-19)

First release: `describe`/`context`/`it`, `before`/`after`, `let`/`let!`/`subject`,
`expect` with `to`/`not_to`, the matchers listed in the README, `be_x`/`have_x`
predicate matchers, `--order rand`/`--seed` (the same order on CRuby and Spinel), and
`--line`/`--example` filters.
