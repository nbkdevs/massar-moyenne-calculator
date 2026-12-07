# frozen_string_literal: true

require_relative "lib/massar_moyenne/version"

Gem::Specification.new do |s|
  s.name        = "massar-moyenne"
  s.version     = MassarMoyenne::VERSION
  s.summary     = "Unofficial Moroccan grade calculator: moyenne, bac average, mentions, Code Massar format check."
  s.description = "Subject and weighted averages out of 20, the bac average (50% national, 25% regional, " \
                  "25% continuous assessment), the national-exam mark you still need, mentions in French and " \
                  "Arabic, an offline Code Massar format check and the 2026-2027 school calendar. " \
                  "Not affiliated with the Ministry of National Education. Library + CLI, no dependencies."
  s.authors     = ["Waliye Massar"]
  s.license     = "MIT"
  s.homepage    = "https://waliyemassar.com/"
  s.files       = Dir["lib/**/*.rb", "exe/*", "README.md", "LICENSE"]
  s.bindir      = "exe"
  s.executables = ["massar-moyenne"]
  s.required_ruby_version = ">= 3.0"
  s.metadata = {
    "homepage_uri" => "https://waliyemassar.com/",
    "source_code_uri" => "https://github.com/nbkdevs/massar-moyenne-calculator",
    "bug_tracker_uri" => "https://github.com/nbkdevs/massar-moyenne-calculator/issues",
    "rubygems_mfa_required" => "true"
  }
end
