# frozen_string_literal: true

require 'spec_helper'
require 'digest'

RSpec.describe 'VoiceML v0.9.17 Conversation updates' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:client) { VoiceML::Client.new(account_sid: account_sid, api_key: 'test-key', base_url: base_url) }
  let(:base_url) { 'https://voiceml.example.test' }
  let(:is_sid) { "IS#{'1' * 32}" }
  let(:ch_sid) { "CH#{'2' * 32}" }
  let(:im_sid) { "IM#{'3' * 32}" }
  let(:us_sid) { "US#{'4' * 32}" }
  let(:json) { { 'Content-Type' => 'application/json' } }
  let(:conversations) { client.conversations_v1.conversations }
  let(:service_scope) { client.conversations_v1.services.scope(is_sid) }
  let(:channel_metadata_body) do
    { conversation_sid: ch_sid, message_sid: im_sid, type: 'whatsapp',
      data: { channel: 'whatsapp' }, url: "#{base_url}/metadata" }.to_json
  end
  let(:webhook_options) do
    { configuration_filters: %w[onMessageAdded onConversationUpdated],
      configuration_triggers: %w[hello help], configuration_replay_after: 41 }
  end
  let(:user_conversation_options) do
    { last_read_message_index: 7, last_read_timestamp: '2026-12-22T10:11:12Z', notification_level: 'muted' }
  end

  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  def operation_entries
    fixture['paths'].values.flat_map do |item|
      item.filter_map { |verb, operation| operation if %w[get post put patch delete head].include?(verb) }
    end
  end

  def expect_webhook_configuration(body)
    pairs = URI.decode_www_form(body)
    filters = pairs.filter_map { |key, value| value if key == 'Configuration.Filters' }
    triggers = pairs.filter_map { |key, value| value if key == 'Configuration.Triggers' }
    expect(filters).to eq(%w[onMessageAdded onConversationUpdated])
    expect(triggers).to eq(%w[hello help])
    expect(pairs).to include(['Configuration.ReplayAfter', '41'])
  end

  it 'vendors 0.9.17 with 201 paths, 355 operations and 55 idempotency operations' do
    idempotent = fixture['paths'].values.sum do |item|
      item.count do |verb, operation|
        next false unless %w[get post put patch delete head].include?(verb)

        parameters = item.fetch('parameters', []) + operation.fetch('parameters', [])
        parameters.any? do |parameter|
          parameter['$ref'] == '#/components/parameters/IdempotencyKey' || parameter['name'] == 'Idempotency-Key'
        end
      end
    end
    expect(VoiceML::VERSION).to eq('0.9.17')
    expect(fixture.dig('info', 'version')).to eq('0.9.17')
    expect(fixture['paths'].length).to eq(201)
    expect(operation_entries.length).to eq(355)
    expect(idempotent).to eq(55)
    expect(Digest::SHA256.file(File.join(__dir__, 'fixtures/voiceml-openapi.json')).hexdigest)
      .to eq('0b93c84d395cba41e618700a8c7a356e349e991fac1acfde9f6118ab7c80ab89')
  end

  it 'fetches account-scoped message channel metadata into its typed model' do
    path = "/v1/Conversations/#{ch_sid}/Messages/#{im_sid}/ChannelMetadata"
    request = stub_request(:get, "#{base_url}#{path}")
              .to_return(status: 200, body: channel_metadata_body, headers: json)
    metadata = conversations.fetch_message_channel_metadata(ch_sid, im_sid)

    expect(metadata).to be_a(VoiceML::ConversationsV1ConversationMessageChannelMetadata)
    expect(metadata.conversation_sid).to eq(ch_sid)
    expect(metadata.message_sid).to eq(im_sid)
    expect(metadata.type).to eq('whatsapp')
    expect(metadata.data).to eq('channel' => 'whatsapp')
    expect(request).to have_been_requested.once
  end

  it 'fetches service-scoped message channel metadata and preserves null channel fields' do
    path = "/v1/Services/#{is_sid}/Conversations/#{ch_sid}/Messages/#{im_sid}/ChannelMetadata"
    body = { conversation_sid: ch_sid, message_sid: im_sid, type: nil, data: nil, url: nil }.to_json
    request = stub_request(:get, "#{base_url}#{path}").to_return(status: 200, body: body, headers: json)
    metadata = service_scope.fetch_message_channel_metadata(ch_sid, im_sid)

    expect(metadata).to be_a(VoiceML::ConversationsV1ConversationMessageChannelMetadata)
    expect(metadata.type).to be_nil
    expect(metadata.data).to be_nil
    expect(metadata.url).to be_nil
    expect(request).to have_been_requested.once
  end

  it 'fetches, updates and deletes a service user conversation' do
    path = "/v1/Services/#{is_sid}/Users/#{us_sid}/Conversations/#{ch_sid}"
    body = { account_sid: account_sid, chat_service_sid: is_sid, conversation_sid: ch_sid,
             user_sid: us_sid, conversation_state: 'active', notification_level: 'muted',
             last_read_message_index: 7, date_created: 'x', date_updated: 'x', url: 'x' }.to_json
    fetch_request = stub_request(:get, "#{base_url}#{path}").to_return(status: 200, body: body, headers: json)
    update_request = stub_request(:post, "#{base_url}#{path}")
                     .with(body: { 'LastReadMessageIndex' => '7', 'LastReadTimestamp' => '2026-12-22T10:11:12Z',
                                   'NotificationLevel' => 'muted' })
                     .to_return(status: 200, body: body, headers: json)
    delete_request = stub_request(:delete, "#{base_url}#{path}").to_return(status: 204, body: '')

    expect(service_scope.fetch_user_conversation(us_sid, ch_sid)).to be_a(VoiceML::ConversationsV1ServiceUserConversation)
    updated = service_scope.update_user_conversation(us_sid, ch_sid, **user_conversation_options)
    expect(updated.last_read_message_index).to eq(7)
    expect(service_scope.delete_user_conversation(us_sid, ch_sid)).to be_nil
    expect(fetch_request).to have_been_requested.once
    expect(update_request).to have_been_requested.once
    expect(delete_request).to have_been_requested.once
  end

  it 'encodes all account and service webhook create/update configuration fields' do
    paths = [
      "/v1/Conversations/#{ch_sid}/Webhooks",
      "/v1/Conversations/#{ch_sid}/Webhooks/WH1",
      "/v1/Services/#{is_sid}/Conversations/#{ch_sid}/Webhooks",
      "/v1/Services/#{is_sid}/Conversations/#{ch_sid}/Webhooks/WH1"
    ]
    bodies = []
    paths.each do |path|
      stub_request(:post, "#{base_url}#{path}")
        .with do |request|
          bodies << request.body
          true
        end
        .to_return(status: 200, body: '{}', headers: json)
    end
    conversations.create_webhook(ch_sid, target: 'webhook', **webhook_options)
    conversations.update_webhook(ch_sid, 'WH1', **webhook_options)
    service_scope.create_webhook(ch_sid, target: 'webhook', **webhook_options)
    service_scope.update_webhook(ch_sid, 'WH1', **webhook_options)

    expect(bodies.length).to eq(4)
    bodies.each { |body| expect_webhook_configuration(body) }
    expect(URI.decode_www_form(bodies[0])).to include(%w[Target webhook])
    expect(URI.decode_www_form(bodies[2])).to include(%w[Target webhook])
    expect(URI.decode_www_form(bodies[1]).map(&:first)).not_to include('Target')
    expect(URI.decode_www_form(bodies[3]).map(&:first)).not_to include('Target')
  end

  it 'decodes null account and service receipt statuses' do
    account = VoiceML::ConversationsV1ConversationMessageReceipt.from_hash('status' => nil)
    service = VoiceML::ConversationsV1ServiceConversationMessageReceipt.from_hash('status' => nil)

    expect(account.status).to be_nil
    expect(service.status).to be_nil
  end

  it 'decodes required address_configurations instead of the former addresses key' do
    page = VoiceML::ConversationsV1ConfigAddressList.new(
      'address_configurations' => [{ 'sid' => "IG#{'5' * 32}" }], 'meta' => {}
    )

    expect(page.address_configurations.first.sid).to eq("IG#{'5' * 32}")
    expect(page).not_to respond_to(:addresses)
  end

  it 'declares the new operation schemas, webhook fields and nullable statuses' do
    ids = operation_entries.map { |operation| operation['operationId'] }
    expect(ids).to include(
      'conversations.v1.conversations.messages.channelMetadata.fetch',
      'conversations.v1.services.conversations.messages.channelMetadata.fetch',
      'conversations.v1.services.users.userConversations.fetch',
      'conversations.v1.services.users.userConversations.update',
      'conversations.v1.services.users.userConversations.delete'
    )
    schemas = fixture.dig('components', 'schemas')
    metadata = schemas.fetch('ConversationsV1ConversationMessageChannelMetadata')
    expect(metadata['required']).to eq(%w[conversation_sid message_sid type data url])
    expect(metadata['properties'].values).to all(satisfy { |schema| Array(schema['type']).include?('null') })
    %w[ConversationsV1ConversationMessageReceipt ConversationsV1ServiceConversationMessageReceipt].each do |name|
      status = schemas.dig(name, 'properties', 'status')
      expect(Array(status['type'])).to include('null')
      expect(status['enum']).to include(nil)
    end
    addresses = schemas.fetch('ConversationsV1ConfigAddressList')
    expect(addresses['required']).to include('address_configurations')
    expect(addresses['properties']).not_to have_key('addresses')
  end
end
