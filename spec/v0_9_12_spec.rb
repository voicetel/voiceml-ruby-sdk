# frozen_string_literal: true

require 'spec_helper'

# Wire-shape tests for the canonical 0.9.12 contract: archived call deletion
# and Calls Day exports from Bulk Export, including their Voice v1 tags.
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
    it 'reports the current version and vendors the current contract' do
      expect(VoiceML::VERSION).to eq('0.9.22')
      expect(fixture.dig('info', 'version')).to eq('0.9.22')
      expect(Gem::Specification.load(File.expand_path('../voiceml.gemspec', __dir__)).version.to_s).to eq('0.9.22')
    end
  end

  describe 'Bulk Export operations' do
    it 'declares the canonical operations, tags, and tag group' do
      archived = fixture.dig('paths', '/v1/Archives/{Date}/Calls/{Sid}', 'delete')
      list = fixture.dig('paths', '/v1/Exports/Calls/Days', 'get')
      fetch = fixture.dig('paths', '/v1/Exports/Calls/Days/{Day}', 'get')

      expect(archived['operationId']).to eq('voice.v1.archives.delete')
      expect(archived['tags']).to eq(['VoiceV1ArchivedCall'])
      expect(list['operationId']).to eq('voice.v1.exportDays.list')
      expect(fetch['operationId']).to eq('voice.v1.exportDays.fetch')
      expect(list['tags']).to eq(['VoiceV1ExportDay'])
      expect(fetch['tags']).to eq(['VoiceV1ExportDay'])
      expect(fixture['components']['schemas']).to include('VoiceV1ExportDay', 'VoiceV1ExportDayList')
      group = fixture['x-tagGroups'].find { |entry| entry['name'] == 'Voice v1 — Archived Calls' }
      expect(group['tags']).to eq(%w[VoiceV1ArchivedCall VoiceV1ExportDay])
      expect(fixture['paths'].length).to eq(205)
    end

    it 'deletes an archived call by date and Call SID and returns nil' do
      request = stub_request(:delete, "#{base_url}/v1/Archives/2026-12-21/Calls/#{call_sid}")
                .to_return(status: 204, body: '')

      archived_calls = client.voice_v1.archived_calls
      expect(archived_calls).to be_a(VoiceML::VoiceV1ArchivedCallsResource)
      expect(archived_calls.delete('2026-12-21', call_sid)).to be_nil
      expect(request).to have_been_requested.once
    end

    it 'lists and decodes Calls Day export resources' do
      body = {
        days: [
          {
            day: '2026-12-21', size: 42, create_date: '2026-12-22T01:02:03Z',
            friendly_name: nil, resource_type: 'Calls', redirect_to: nil
          }
        ],
        meta: { key: 'days', page: 1, page_size: 50, next_page_url: nil }
      }
      request = stub_request(:get, "#{base_url}/v1/Exports/Calls/Days")
                .to_return(status: 200, body: body.to_json,
                           headers: { 'Content-Type' => 'application/json' })

      page = client.voice_v1.export_days.list

      expect(page).to be_a(VoiceML::VoiceV1ExportDayList)
      expect(page.days.first).to be_a(VoiceML::VoiceV1ExportDay)
      expect(page.days.first.day).to eq('2026-12-21')
      expect(page.days.first.size).to eq(42)
      expect(page.days.first.resource_type).to eq('Calls')
      expect(page.key).to eq('days')
      expect(request).to have_been_requested.once
    end

    it 'fetches a Calls Day file through its presigned redirect' do
      day = '2026-12-21'
      signed_url = 'https://signed.example.test/calls.json.gz'
      initial = stub_request(:get, "#{base_url}/v1/Exports/Calls/Days/#{day}")
                .to_return(status: 302, headers: { 'Location' => signed_url })
      download = stub_request(:get, signed_url)
                 .to_return(status: 200, body: 'gzip-bytes',
                            headers: { 'Content-Type' => 'application/gzip', 'X-Amz-Id-2' => 'signed' })

      result = client.voice_v1.export_days.fetch(day)

      expect(result).to be_a(VoiceML::ExportDownload)
      expect(result.date).to eq(day)
      expect(result.content).to eq('gzip-bytes')
      expect(result.content_type).to eq('application/gzip')
      expect(result.via_redirect).to be(true)
      expect(initial).to have_been_requested.once
      expect(download).to have_been_requested.once
    end
  end
end
