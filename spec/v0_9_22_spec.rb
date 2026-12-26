# frozen_string_literal: true

require 'spec_helper'
require 'digest'

# Wire-shape tests for canonical 0.9.22 SIP Domain MessageWaiting.
RSpec.describe 'VoiceML v0.9.22 — SIP Domain MessageWaiting' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:domain_sid)  { "SD#{'1' * 32}" }
  let(:base_url)    { 'https://voiceml.example.test' }
  let(:client)      { VoiceML::Client.new(account_sid: account_sid, api_key: 'test-key', base_url: base_url) }
  let(:json)        { { 'Content-Type' => 'application/json' } }
  let(:username)    { 'alice.1' }
  let(:path)        { "/2010-04-01/Accounts/#{account_sid}/SIP/Domains/#{domain_sid}/MessageWaiting/#{username}.json" }

  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  def mw_json(overrides = {})
    {
      'account_sid' => account_sid,
      'domain_sid' => domain_sid,
      'username' => username,
      'new_messages' => 3,
      'old_messages' => 1,
      'messages_waiting' => true,
      'date_updated' => 'Sat, 26 Dec 2026 12:00:00 +0000',
      'uri' => path
    }.merge(overrides)
  end

  it 'fetches the exact user route and decodes counts' do
    stub = stub_request(:get, "#{base_url}#{path}")
           .to_return(status: 200, headers: json, body: JSON.generate(mw_json))
    out = client.sip.domains.fetch_message_waiting(domain_sid, username)
    expect(stub).to have_been_requested.once
    expect(out).to be_a(VoiceML::SipMessageWaiting)
    expect(out.username).to eq(username)
    expect(out.new_messages).to eq(3)
    expect(out.old_messages).to eq(1)
    expect(out.messages_waiting).to be(true)
    expect(out['uri']).to eq(path)
  end

  it 'updates with form counts, answers 201 first report and omits unset fields' do
    post = stub_request(:post, "#{base_url}#{path}")
           .with(body: { 'NewMessages' => '4', 'OldMessages' => '2' })
           .to_return(status: 201, headers: json, body: JSON.generate(mw_json))
    only_old = stub_request(:post, "#{base_url}#{path}")
               .with(body: { 'OldMessages' => '0' })
               .to_return(status: 200, headers: json, body: JSON.generate(mw_json('old_messages' => 0)))
    created = client.sip.domains.update_message_waiting(domain_sid, username, new_messages: 4, old_messages: 2)
    updated = client.sip.domains.update_message_waiting(domain_sid, username, old_messages: 0)
    expect(post).to have_been_requested.once
    expect(only_old).to have_been_requested.once
    expect(created.new_messages).to eq(3)
    expect(updated.old_messages).to eq(0)
  end

  it 'deletes without a body and returns nil' do
    stub = stub_request(:delete, "#{base_url}#{path}")
           .with { |req| req.body.to_s.empty? }
           .to_return(status: 204, body: '')
    expect(client.sip.domains.delete_message_waiting(domain_sid, username)).to be_nil
    expect(stub).to have_been_requested.once
  end

  it 'percent-encodes a username containing a plus' do
    encoded = "/2010-04-01/Accounts/#{account_sid}/SIP/Domains/#{domain_sid}/MessageWaiting/alice%2B1.json"
    stub = stub_request(:get, "#{base_url}#{encoded}")
           .to_return(status: 200, headers: json,
                      body: JSON.generate(mw_json('username' => 'alice+1', 'uri' => encoded)))
    out = client.sip.domains.fetch_message_waiting(domain_sid, 'alice+1')
    expect(stub).to have_been_requested.once
    expect(out.username).to eq('alice+1')
  end

  it 'rejects unknown update kwargs and surfaces canonical 20404' do
    expect { client.sip.domains.update_message_waiting(domain_sid, username, bogus: 1) }
      .to raise_error(ArgumentError, /unknown keyword/)
    stub_request(:get, "#{base_url}#{path}")
      .to_return(status: 404, headers: json,
                 body: JSON.generate(code: 20_404, message: 'The requested resource was not found',
                                     more_info: 'https://www.twilio.com/docs/errors/20404', status: 404))
    expect { client.sip.domains.fetch_message_waiting(domain_sid, username) }
      .to raise_error(VoiceML::NotFoundError) { |err|
        expect(err.status_code).to eq(404)
        expect(err.code).to eq(20_404)
      }
  end

  it 'vendors 0.9.22 with 205 paths, 364 operations and the MessageWaiting operations' do
    expect(VoiceML::VERSION).to eq('0.9.22')
    expect(fixture.dig('info', 'version')).to eq('0.9.22')
    expect(fixture['paths'].length).to eq(205)
    ops = fixture['paths'].values.sum do |item|
      item.count { |verb, op| %w[get post put patch delete head].include?(verb) && op.is_a?(Hash) && op['operationId'] }
    end
    expect(ops).to eq(364)
    expect(Digest::SHA256.file(File.join(__dir__, 'fixtures/voiceml-openapi.json')).hexdigest)
      .to eq('2475aaa684b36d134e0a7fec817b881ef3a1d55ff48561fa0ebdf1d6db12624b')
    item = fixture.dig(
      'paths',
      '/2010-04-01/Accounts/{AccountSid}/SIP/Domains/{DomainSid}/MessageWaiting/{Username}.json'
    )
    expect(item['get']['operationId']).to eq('sip_message_waiting.fetch')
    expect(item['post']['operationId']).to eq('sip_message_waiting.update')
    expect(item['delete']['operationId']).to eq('sip_message_waiting.delete')
    expect(item.dig('get', 'responses', '200', 'content', 'application/json', 'schema', '$ref'))
      .to eq('#/components/schemas/SipMessageWaiting')
    expect(item.dig('post', 'requestBody', 'content', 'application/x-www-form-urlencoded', 'schema', 'properties').keys)
      .to eq(%w[NewMessages OldMessages])
  end
end
