# Contributing

## First contribution walkthrough

1. Install Ruby (>= 3.4 for the snapshot test, >= 3.3 for the gem), Bundler, `rbs` (`gem install rbs`) and Spinel (`spin` and `spinel` on `PATH`).
2. Edit `lib/spin_spec/` and add cases in `test/spin_spec_test.rb` (and update `test/spin_spec_test.expected` intentionally after checking CRuby output).
3. Change `sig/spin_spec.rbs` together with any public method, then run `./bin/verify` and `./bin/spec`. Both CRuby (isolated gem + Bundler) and Spinel (`spin test` + sibling native consumer) must match byte for byte. Run `bin/lint` too.
4. Keep CRuby-only test dependencies outside `test/*.rb` so `spin test` stays self-contained.

## Reporting Spinel differences

If a small pure-Ruby example behaves differently on CRuby vs Spinel:

1. Check [Spinel's current limitations](https://github.com/matz/spinel/blob/master/docs/limitations.md) first.
2. Reduce the issue to one self-contained file using synthetic data.
3. Include exact versions (`ruby --version`, `spinel --version`, `uname -sm`, `cc --version`) and follow [upstream contribution guidance](https://github.com/matz/spinel/blob/master/CONTRIBUTING.md) for compiler bugs.
