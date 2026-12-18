# frozen_string_literal: true

require "spin_spec"

puts "version=#{SpinSpec::VERSION}"
puts "init_count=#{SpinSpec.init_count}"
puts "ascii=#{SpinSpec.label("ruby")}"
puts "trimmed=#{SpinSpec.label("  spinel  ")}"
puts "unicode=#{SpinSpec.label("ルビー ruby")}"
puts "tags=#{SpinSpec.join_tags(["ruby", "", "  ", "ルビー", nil, "native"])}"
puts "empty_tags=#{SpinSpec.join_tags([])}"

begin
  SpinSpec.label("   ")
  puts "blank_error=missed"
rescue ArgumentError => e
  puts "blank_error=#{e.message}"
end

begin
  SpinSpec.label(nil)
  puts "nil_error=missed"
rescue ArgumentError => e
  puts "nil_error=#{e.message}"
end
