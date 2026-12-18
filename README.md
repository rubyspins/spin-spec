# spin-spec

A minimal, dependency-free Ruby gem template that works on **CRuby** (via RubyGems and Bundler) and **Spinel** (via `spin` packages and native AOT compilation) from day one.

Built on top of upstream Spinel's library workflow (`spin new mylib --lib`) with RubyGems packaging, dual-spelling `Bundler.require` support, single-initialization checks, and cross-runtime parity verification.

## Quick start

### Option A: Create a sibling gem locally

```sh
./bin/new-gem spin-slug          # Ruby Spins family name
# or any independent name:
./bin/new-gem my-library
```

`bin/new-gem` creates a clean sibling directory (`../spin-slug`) without touching this template checkout, copying `.git`, or inheriting credentials.

### Option B: GitHub "Use this template"

After creating your repository from this template and cloning it locally, run the one-time in-place rename:

```sh
./bin/new-gem --in-place spin-slug
```

Then update the editable metadata in `spin-slug.gemspec`, `LICENSE`, and this `README.md`.

### Verify both runtimes

```sh
./bin/verify
```

`bin/verify` exits nonzero if any tool is missing, compilation fails, or CRuby and Spinel disagree:

1. Checks version agreement across `spin.toml`, `lib/spin_spec.rb`, and `spin-spec.gemspec`.
2. Runs `ruby -Ilib test/spin_spec_test.rb` and `spin test` against the committed `test/spin_spec_test.expected` snapshot (never silently regenerating snapshots).
3. Builds and installs the `.gem` into an isolated `GEM_HOME`/`GEM_PATH`, runs `bundle install --local` with a plain `Gemfile` (`gem "spin-spec"`, no `require:` override), asserts `Bundler.require` defines the exact constant and version, and checks both require orders execute initialization exactly once.
4. Scaffolds an independent sibling Spinel app (`spin new consumer && spin add spin-spec --path ...`), tests each literal `require` spelling via `spin run`, and compares stdout and exit status against the installed CRuby gem.

## Package layout (one implementation)

| File | Responsibility |
| --- | --- |
| `lib/spin_spec.rb` | Canonical `SpinSpec` implementation |
| `lib/spin-spec.rb` | `require_relative "spin_spec"` for plain `Bundler.require` |
| `spin-spec.rb` | `require_relative "lib/spin_spec"` for `spin` package default `require "spin-spec"` |
| `spin_spec.rb` | `require_relative "lib/spin_spec"` for explicit native `require "spin_spec"` |
| `spin.toml` | Spinel package manifest (`[package]` name and version) |
| `spin-spec.gemspec` | RubyGems package specification (works before first git commit) |
| `test/spin_spec_test.rb` | Pure Spinel-compilable parity test (CRuby-only tooling stays in `bin/verify`) |

For single-word gem names without hyphens (for example `mylib`), `bin/new-gem` omits the redundant hyphenated forwarding files automatically.

## Compatibility & tested revisions

Report only verified combinations here. Distinguish upstream `matz/spinel` releases from fork builds.

| Runtime | Revision / tag | OS & arch | Compiler | Verified checks |
| --- | --- | --- | --- | --- |
| CRuby | `4.0.10` (`a704b7cd95`) | macOS arm64 | — | Direct test, isolated gem install, `Bundler.require`, dual-order load |
| Spinel (fork pin) | `2026.11.29+5440` (`2cee0d012074`) | macOS arm64 | Apple clang 17.0.0 | `spin test`, sibling `--path` and `--git` consumer apps |
| Spinel (upstream release) | `2026.11.29` (`355f03cb3c2b`) | Linux amd64, macOS arm64 | System `cc` | Configured in `.github/workflows/ci.yml` (verified in CI) |

### Upstream Spinel references (pinned to `2026.11.29`)

- [Library workflow (`docs/spin.md`)](https://github.com/matz/spinel/blob/355f03cb3c2b2fa2ce345dce8986419a0e8b815d/docs/spin.md#starting-a-library)
- [Limitations (`docs/limitations.md`)](https://github.com/matz/spinel/blob/355f03cb3c2b2fa2ce345dce8986419a0e8b815d/docs/limitations.md)
- [`require` resolution (`docs/require.md`)](https://github.com/matz/spinel/blob/355f03cb3c2b2fa2ce345dce8986419a0e8b815d/docs/require.md)
- [Upstream contribution guidance (`CONTRIBUTING.md`)](https://github.com/matz/spinel/blob/355f03cb3c2b2fa2ce345dce8986419a0e8b815d/CONTRIBUTING.md)

### Known gaps

- `spin` resolves package root requires relative to the package root, while RubyGems/Bundler resolves from `lib/`. Keeping the thin root and `lib/` forwarding files bridges both worlds with one implementation.
- Dynamic `require` expressions and runtime `$LOAD_PATH` mutations are unsupported under Spinel AOT (`--strict-require` / `spin build`); keep every `require` literal.
- Publishing to RubyGems and `spin-index` is intentionally manual so maintainers review versions, metadata, and compatibility tables before shipping.

## License

MIT — see [LICENSE](LICENSE).
