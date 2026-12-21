# frozen_string_literal: true

require 'spec_helper'

# Wire-shape tests for the canonical 0.9.12 contract: archived call deletion
# from Bulk Export, including its Voice v1 tag and tag group.
RSpec.describe 'VoiceML v0.9.12 — canonical 0.9.12 contract' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:api_key)     { 'secret-key-1234' }
  let(:base_url)    { 'https://voiceml.example.test' }
  let(:client)      { VoiceML::Client.new(account_sid: account_sid, api_key: api_key, base_url: base_url) }
  let(:call_sid)    { "CA#{'b' * 32}" }

  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  describe 'version' do
    it 'reports 0.9.12 and vendors the canonical 0.9.12 contract' do
      expect(VoiceML::VERSION).to eq('0.9.12')
      expect(fixture.dig('info', 'version')).to eq('0.9.12')
      expect(Gem::Specification.load(File.expand_path('../voiceml.gemspec', __dir__)).version.to_s).to eq('0.9.12')
    end
  end

  describe 'archived call deletion' do
    it 'declares the canonical operation, tag, and tag group' do
      path = '/v1/Archives/{Date}/Calls/{Sid}'
      operation = fixture.dig('paths', path, 'delete')

      expect(operation['operationId']).to eq('voice.v1.archives.delete')
      expect(operation['tags']).to eq(['VoiceV1ArchivedCall'])
      group = fixture['x-tagGroups'].find { |entry| entry['name'] == 'Voice v1 — Archived Calls' }
      expect(group['tags']).to eq(['VoiceV1ArchivedCall', 'VoiceV1ExportDay'])
      expect(fixture['paths'].length).to eq(197)
    end

    it 'deletes an archived call by date and Call SID and returns nil' do
      request = stub_request(:delete, "#{base_url}/v1/Archives/2026-12-21/Calls/#{call_sid}")
                .to_return(status: 204, body: '')

      archived_calls = client.voice_v1.archived_calls
      expect(archived_calls).to be_a(VoiceML::VoiceV1ArchivedCallsResource)
      expect(archived_calls.delete('2026-12-21', call_sid)).to be_nil
      expect(request).to have_been_requested.once
    end
  end
end
