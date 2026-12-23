# frozen_string_literal: true

require 'spec_helper'

# Wire-shape tests for the canonical 0.9.11 contract: Message Feedback
# requires Outcome, Call update accepts TimeLimit, and participant create
# accepts Byoc.
RSpec.describe 'VoiceML v0.9.11 — canonical 0.9.11 contract' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:api_key)     { 'secret-key-1234' }
  let(:base_url)    { 'https://voiceml.example.test' }
  let(:client)      { VoiceML::Client.new(account_sid: account_sid, api_key: api_key, base_url: base_url) }
  let(:json)        { { 'Content-Type' => 'application/json' } }
  let(:call_sid)    { "CA#{'b' * 32}" }
  let(:conf_sid)    { "CF#{'a' * 32}" }
  let(:message_sid) { "SM#{'2' * 32}" }

  def api_path(*parts)
    "/2010-04-01/Accounts/#{account_sid}/#{parts.join('/')}.json"
  end

  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  describe 'version' do
    it 'reports the current version and vendors the current contract' do
      expect(VoiceML::VERSION).to eq('0.9.18')
      expect(fixture.dig('info', 'version')).to eq('0.9.18')
      expect(Gem::Specification.load(File.expand_path('../voiceml.gemspec', __dir__)).version.to_s).to eq('0.9.18')
    end
  end

  describe '#calls.update' do
    it 'sends time_limit as the TimeLimit form field' do
      stub = stub_request(:post, "#{base_url}#{api_path('Calls', call_sid)}")
             .with(body: hash_including('TimeLimit' => '90'))
             .to_return(status: 200,
                        body: { sid: call_sid, account_sid: account_sid, status: 'in-progress' }.to_json,
                        headers: json)

      call = client.calls.update(call_sid, time_limit: 90)

      expect(stub).to have_been_requested.once
      expect(call.sid).to eq(call_sid)
    end
  end

  describe '#conferences.create_participant' do
    it 'sends byoc as the Byoc form field' do
      stub = stub_request(:post, "#{base_url}#{api_path('Conferences', conf_sid, 'Participants')}")
             .with(body: hash_including(
               'From' => '+14155550101', 'To' => '+14155550100',
               'Byoc' => 'BY0123456789abcdef0123456789abcdef'
             ))
             .to_return(status: 201,
                        body: { call_sid: call_sid, conference_sid: conf_sid, status: 'queued' }.to_json,
                        headers: json)

      participant = client.conferences.create_participant(
        conf_sid,
        from: '+14155550101', to: '+14155550100',
        byoc: 'BY0123456789abcdef0123456789abcdef'
      )

      expect(stub).to have_been_requested.once
      expect(participant.call_sid).to eq(call_sid)
    end
  end

  describe '#messages.create_feedback' do
    it 'requires outcome and posts it on success' do
      stub = stub_request(:post, "#{base_url}#{api_path('Messages', message_sid, 'Feedback')}")
             .with(body: 'Outcome=unconfirmed')
             .to_return(status: 200,
                        body: { account_sid: account_sid, message_sid: message_sid,
                                outcome: 'unconfirmed',
                                date_created: 'Mon, 17 Oct 2026 12:00:00 +0000',
                                date_updated: 'Mon, 17 Oct 2026 12:00:00 +0000',
                                uri: api_path('Messages', message_sid, 'Feedback') }.to_json,
                        headers: json)

      feedback = client.messages.create_feedback(message_sid, outcome: 'unconfirmed')

      expect(stub).to have_been_requested.once
      expect(feedback.outcome).to eq('unconfirmed')
      expect { client.messages.create_feedback(message_sid) }
        .to raise_error(ArgumentError, /missing keyword/)
    end
  end
end
