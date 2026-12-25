# frozen_string_literal: true

require 'spec_helper'
require 'digest'

# Wire-shape tests for canonical 0.9.21 Voice v2 Recording Configurations CRUD.
RSpec.describe 'VoiceML v0.9.21 — Voice v2 Recording Configurations' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:base_url)    { 'https://voiceml.example.test' }
  let(:client)      { VoiceML::Client.new(account_sid: account_sid, api_key: 'test-key', base_url: base_url) }
  let(:json)        { { 'Content-Type' => 'application/json' } }
  let(:cfg_id)      { 'voice_recordingconfiguration_01manqhpqnfa38k84en03gqd4b' }
  let(:root)        { '/v2/Configurations/Recording' }
  let(:resources)   { client.voice_v2_recording_configurations }

  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  def cfg_json
    {
      'account_sid' => account_sid,
      'configuration' => {
        'callRecordingStatusCallback' => { 'events' => %w[completed], 'method' => 'POST',
                                           'url' => 'https://example.com/cb' },
        'compositionPolicy' => { 'channels' => 'mono', 'track' => nil, 'trim' => 'do-not-trim' },
        'conferenceRecordingStatusCallback' => nil,
        'configurationType' => 'Recording',
        'features' => [{ 'description' => nil, 'featureId' => 'feat1', 'type' => 'transcriptionConfiguration' }],
        'mediaTransformations' => nil
      },
      'date_created' => '2026-12-25T04:32:00Z',
      'date_updated' => '2026-12-25T04:32:00Z',
      'description' => 'desc',
      'id' => cfg_id,
      'unique_name' => 'my_cfg'
    }
  end

  it 'posts JSON body with snake_case outer keys and decodes typed nested models' do
    stub = stub_request(:post, "#{base_url}#{root}")
           .with do |req|
             body = JSON.parse(req.body)
             req.headers['Content-Type'].to_s.include?('application/json') &&
               body == {
                 'configuration' => { 'configurationType' => 'Recording',
                                      'compositionPolicy' => { 'channels' => 'mono' } },
                 'description' => 'desc',
                 'unique_name' => 'my_cfg'
               }
           end
           .to_return(status: 201, headers: json, body: JSON.generate(cfg_json))

    out = resources.create(
      configuration: { 'configurationType' => 'Recording', 'compositionPolicy' => { 'channels' => 'mono' } },
      description: 'desc',
      unique_name: 'my_cfg'
    )

    expect(stub).to have_been_requested.once
    expect(out).to be_a(VoiceML::VoiceV2RecordingConfiguration)
    expect(out.id).to eq(cfg_id)
    expect(out.account_sid).to eq(account_sid)
    expect(out.unique_name).to eq('my_cfg')
    expect(out.configuration.configuration_type).to eq('Recording')
    expect(out.configuration.composition_policy.channels).to eq('mono')
    expect(out.configuration.composition_policy.trim).to eq('do-not-trim')
    expect(out.configuration.call_recording_status_callback.method).to eq('POST')
    expect(out.configuration.features.first.feature_id).to eq('feat1')
    expect(out['unique_name']).to eq('my_cfg')
    expect(out.to_h['configuration']['configurationType']).to eq('Recording')
  end

  it 'fetches by id or unique_name on exact item route without .json' do
    by_id = stub_request(:get, "#{base_url}#{root}/#{cfg_id}").to_return(status: 200, headers: json,
                                                                         body: JSON.generate(cfg_json))
    by_name = stub_request(:get, "#{base_url}#{root}/my_cfg").to_return(status: 200, headers: json,
                                                                        body: JSON.generate(cfg_json))

    expect(resources.fetch(cfg_id).id).to eq(cfg_id)
    expect(resources.fetch('my_cfg').unique_name).to eq('my_cfg')
    expect(by_id).to have_been_requested.once
    expect(by_name).to have_been_requested.once
  end

  it 'lists with camelCase pageSize/pageToken query and decodes content/meta' do
    page = {
      'content' => [cfg_json],
      'meta' => {
        'direct_token' => true, 'list_key' => 'content', 'next_token' => 'tok2',
        'page_size' => 1, 'previous_token' => ''
      }
    }
    stub = stub_request(:get, "#{base_url}#{root}")
           .with(query: { 'pageSize' => '1', 'pageToken' => 'tok prev' })
           .to_return(status: 200, headers: json, body: JSON.generate(page))

    out = resources.list(page_size: 1, page_token: 'tok prev')
    expect(stub).to have_been_requested.once
    expect(out.content.length).to eq(1)
    expect(out.content.first).to be_a(VoiceML::VoiceV2RecordingConfiguration)
    expect(out.content.first.id).to eq(cfg_id)
    expect(out.meta).to be_a(VoiceML::VoiceV2RecordingConfigurationListMeta)
    expect(out.meta.next_token).to eq('tok2')
    expect(out.meta.page_size).to eq(1)
    expect(out.meta.direct_token).to be(true)
  end

  it 'puts full replacement body and sends bodyless delete returning nil' do
    put_stub = stub_request(:put, "#{base_url}#{root}/#{cfg_id}")
               .with { |req| JSON.parse(req.body) == { 'configuration' => { 'configurationType' => 'Recording' } } }
               .to_return(status: 200, headers: json, body: JSON.generate(cfg_json))
    del_stub = stub_request(:delete, "#{base_url}#{root}/#{cfg_id}")
               .with { |req| req.body.to_s.empty? }
               .to_return(status: 204, body: '')

    expect(resources.update(cfg_id, configuration: { 'configurationType' => 'Recording' }).id).to eq(cfg_id)
    expect(resources.delete(cfg_id)).to be_nil
    expect(put_stub).to have_been_requested.once
    expect(del_stub).to have_been_requested.once
  end

  it 'rejects unknown body kwargs locally and surfaces canonical 46004 on unknown id' do
    expect { resources.create(configuration: {}, bogus_field: 1) }.to raise_error(ArgumentError, /unknown keyword/)
    stub_request(:get, "#{base_url}#{root}/missing")
      .to_return(status: 404, headers: json,
                 body: JSON.generate(code: 46_004, message: 'Recording: Configuration not found in account',
                                     more_info: 'https://www.twilio.com/docs/errors/46004', status: 404))
    expect { resources.fetch('missing') }.to raise_error(VoiceML::NotFoundError) { |e|
      expect(e.status_code).to eq(404)
      expect(e.code).to eq(46_004)
    }
  end

  it 'vendors 0.9.21 with 204 paths, 361 operations and all five Recording Configuration ops' do
    expect(VoiceML::VERSION).to eq('0.9.21')
    expect(fixture.dig('info', 'version')).to eq('0.9.21')
    expect(fixture['paths'].length).to eq(204)
    ops = fixture['paths'].values.sum do |item|
      item.count { |verb, op| %w[get post put patch delete head].include?(verb) && op.is_a?(Hash) && op['operationId'] }
    end
    expect(ops).to eq(361)
    expect(Digest::SHA256.file(File.join(__dir__, 'fixtures/voiceml-openapi.json')).hexdigest)
      .to eq('dc90b51a09f7e524ef03901327b356a29221bc6bad7427c14e0e2e88228a5c69')

    col = fixture.dig('paths', '/v2/Configurations/Recording')
    item = fixture.dig('paths', '/v2/Configurations/Recording/{IdOrUniqueName}')
    expect(col['get']['operationId']).to eq('voice.v2.recordingConfigurations.list')
    expect(col['post']['operationId']).to eq('voice.v2.recordingConfigurations.create')
    expect(item['get']['operationId']).to eq('voice.v2.recordingConfigurations.fetch')
    expect(item['put']['operationId']).to eq('voice.v2.recordingConfigurations.update')
    expect(item['delete']['operationId']).to eq('voice.v2.recordingConfigurations.delete')
  end
end
