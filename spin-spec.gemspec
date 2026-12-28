# frozen_string_literal: true

require_relative "lib/spin_spec"

Gem::Specification.new do |spec|
  spec.name = "spin-spec"
  spec.version = SpinSpec::VERSION
  spec.authors = ["spin-spec contributors"]
  spec.homepage = "https://github.com/rubyspins/spin-spec"
  spec.summary = "RSpec-style describe/it specs for CRuby and Spinel."
  spec.description = "describe, it, let, before/after and expect matchers that run on CRuby and compile to native binaries with Spinel."
  spec.license = "MIT"
  spec.metadata = {
    "changelog_uri" => "https://github.com/rubyspins/spin-spec/blob/main/CHANGELOG.md",
    "source_code_uri" => "https://github.com/rubyspins/spin-spec",
"rubygems_mfa_required" => "true"
  }
  spec.required_ruby_version = ">= 3.3"

  # Explicit file list works before the first git commit and ships both require spellings.
  spec.files = [
    "LICENSE",
    "README.md",
    "CHANGELOG.md",
    "spin.toml",
    "spin-spec.rb",
    "spin_spec.rb",
    *Dir.glob("lib/**/*.rb", base: __dir__).sort,
    *Dir.glob("sig/**/*.rbs", base: __dir__).sort
  ].uniq
  spec.require_paths = ["lib"]
  # rbs -I sig validate checks the signatures in sig/ (bin/verify runs it).
  spec.add_development_dependency "rbs", ">= 3.4", "< 5"
end
