# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'VCR cassettes' do
  Dir[File.join(__dir__, 'fixtures/vcr_cassettes/*.yml')].sort.each do |path|
    it "#{File.basename(path)} contains no credentials or real SIM data" do
      content = File.read(path)

      expect(content).not_to match(/\b(?:Basic|Bearer) \S/)
      expect(content).not_to match(/eyJ[\w-]{15,}/)
      expect(content).not_to match(/Set-Cookie/i)
      expect(content.scan(CassetteSanitizer::ICCID)).to all(match(CassetteSanitizer::FAKE_ICCID))
      expect(content.scan(/"imsi"\s*:\s*"(\d+)"/).flatten).to all(start_with('901400000000'))
      expect(content.scan(/"msisdn"\s*:\s*"(\d+)"/).flatten).to all(start_with('882200000000'))
      expect(content.scan(/"imei"\s*:\s*"(\d+)"/).flatten).to all(start_with('8600000000000'))
    end
  end
end
