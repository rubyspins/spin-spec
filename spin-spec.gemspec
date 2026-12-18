# frozen_string_literal: true

require_relative "lib/spin_spec"

Gem::Specification.new do |spec|
  spec.name = "spin-spec"
  spec.version = SpinSpec::VERSION
  spec.authors = ["Library Maintainers"]
  spec.summary = "Minimal CRuby and Spinel compatible Ruby library (spin-spec)."
  spec.description = "Dependency-free Ruby library verified on both CRuby and Spinel."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  # Explicit file list works before the first git commit and ships both require spellings.
  spec.files = [
    "LICENSE",
    "README.md",
    "spin.toml",
    "spin-spec.rb",
    "spin_spec.rb",
    *Dir.glob("lib/**/*.rb", base: __dir__).sort,
  ].uniq
  spec.require_paths = ["lib"]
end
