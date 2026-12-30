# frozen_string_literal: true

# Removes credentials and SIM/device identifiers from everything VCR records.
# Identifiers are replaced consistently, so the same card keeps the same fake number.
class CassetteSanitizer
  AUTH_PLACEHOLDER = '<AUTHORIZATION>'
  TOKEN_PLACEHOLDER = '<ACCESS_TOKEN>'
  FAKE_ICCID = /\A8988000000000000\d{3}\z/.freeze
  ICCID = /(?<!\d)89\d{17,18}(?!\d)/.freeze
  TOKEN = /("access_token"\s*:\s*")[^"]*(")/.freeze
  FIELDS = {
    'imsi' => '901400000000%03d',
    'msisdn' => '882200000000%03d',
    'imei' => '8600000000000%03d',
    'ip_address' => '10.0.0.%d',
    'sgsn_ip_address' => '192.0.2.%d',
    'sgsn_number' => '48000000%03d',
    'lac' => '%d',
    'cid' => '%d'
  }.freeze

  def initialize
    @fakes = Hash.new { |hash, kind| hash[kind] = {} }
  end

  def call(interaction)
    interaction.request.uri = scrub(interaction.request.uri)
    [interaction.request, interaction.response].each do |message|
      message.body = scrub(message.body)
      message.headers.delete('Set-Cookie')
      message.headers.transform_values! { |values| Array(values).map { |value| scrub(value) } }
      message.headers['Authorization'] = [AUTH_PLACEHOLDER] if message.headers.key?('Authorization')
    end
  end

  def scrub(text)
    return text if text.nil? || text.empty?

    text = text.gsub(TOKEN) { "#{Regexp.last_match(1)}#{TOKEN_PLACEHOLDER}#{Regexp.last_match(2)}" }
    text = text.gsub(ICCID) { |iccid| iccid.match?(FAKE_ICCID) ? iccid : fake('iccid', iccid, '8988000000000000%03d') }
    FIELDS.reduce(text) do |result, (field, format)|
      result.gsub(/("#{field}"\s*:\s*"?)([\d.]+)/) do
        "#{Regexp.last_match(1)}#{fake(field, Regexp.last_match(2), format)}"
      end
    end
  end

  private

  def fake(kind, value, format)
    known = @fakes[kind]
    known[value] ||= format(format, known.size + 1)
  end
end
