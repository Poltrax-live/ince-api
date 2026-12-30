# frozen_string_literal: true

require 'ince-api'
require 'vcr'
require_relative 'support/cassette_sanitizer'

VCR.configure do |config|
  config.cassette_library_dir = 'spec/fixtures/vcr_cassettes'
  config.hook_into :webmock

  # This repository is public: never let real credentials or SIM data reach a cassette.
  sanitizer = CassetteSanitizer.new
  config.before_record { |interaction| sanitizer.call(interaction) }
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
end
