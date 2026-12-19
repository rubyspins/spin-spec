# frozen_string_literal: true

require_relative "../spin_spec"

# A spec file that raised while loading runs nothing and keeps Ruby's own
# failure status: its examples may be incomplete.
at_exit { exit SpinSpec.run($stdout, ARGV) if $!.nil? }
