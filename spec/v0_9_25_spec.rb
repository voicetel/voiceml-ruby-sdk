# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'VoiceML v0.9.25 — nullable service webhook method' do
  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  it 'declares the webhook method as nullable with GET, POST and null enum values' do
    method = fixture.dig(
      'components', 'schemas', 'ConversationsV1ServiceWebhookConfiguration', 'properties', 'method'
    )

    expect(method['type']).to eq(%w[string null])
    expect(method['enum']).to eq(['GET', 'POST', nil])
  end

  it 'decodes a null webhook method with the existing model' do
    configuration = VoiceML::ConversationsV1ServiceWebhookConfiguration.from_hash(
      'account_sid' => 'AC00000000000000000000000000000001',
      'method' => nil
    )

    expect(configuration).to be_a(VoiceML::ConversationsV1ServiceWebhookConfiguration)
    expect(configuration.method).to be_nil
  end
end
