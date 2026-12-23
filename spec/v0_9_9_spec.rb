# frozen_string_literal: true

require 'spec_helper'

# Wire-shape tests for the canonical 0.9.9 contract: the conference and
# participant controls, Page/PageToken on the v1/v2 lists, RequestedChannels,
# the recording-create Trim field, the RetentionBackupEnabled and AdvancedOptOut
# extensions, VoiceCallerIdLookup and the full typed IncomingPhoneNumbers bodies,
# Application.public_application_connect_enabled, the nullable Pricing
# PhoneNumber country, the optional Idempotency-Key header and a fixture-driven
# nullability audit of every response model.
RSpec.describe 'VoiceML v0.9.9 — canonical 0.9.9 contract' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:api_key)     { 'secret-key-1234' }
  let(:base_url)    { 'https://voiceml.example.test' }
  let(:client)      { VoiceML::Client.new(account_sid: account_sid, api_key: api_key, base_url: base_url) }
  let(:json)        { { 'Content-Type' => 'application/json' } }
  let(:conference_sid) { "CF#{'a' * 32}" }
  let(:call_sid)       { "CA#{'b' * 32}" }

  def api_path(*parts, suffix: '.json')
    "/2010-04-01/Accounts/#{account_sid}/#{parts.join('/')}#{suffix}"
  end

  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  def form_of(request)
    URI.decode_www_form(request.body)
  end

  describe 'version' do
    it 'reports the current version and vendors the current contract' do
      expect(VoiceML::VERSION).to eq('0.9.18')
      expect(fixture.dig('info', 'version')).to eq('0.9.18')
      expect(Gem::Specification.load(File.expand_path('../voiceml.gemspec', __dir__)).version.to_s).to eq('0.9.18')
    end
  end

  describe 'conferences.update' do
    it 'sends AnnounceUrl/AnnounceMethod without a Status when none is given' do
      stub = stub_request(:post, "#{base_url}#{api_path('Conferences', conference_sid)}")
             .with { |req| form_of(req) == [%w[AnnounceUrl https://example.com/a.xml], %w[AnnounceMethod GET]] }
             .to_return(status: 200, body: { sid: conference_sid, status: 'in-progress' }.to_json, headers: json)

      conference = client.conferences.update(conference_sid, announce_url: 'https://example.com/a.xml',
                                                             announce_method: 'GET')

      expect(stub).to have_been_requested.once
      expect(conference.sid).to eq(conference_sid)
    end

    it 'keeps end_conference as Status=completed and passes update kwargs through' do
      stub = stub_request(:post, "#{base_url}#{api_path('Conferences', conference_sid)}")
             .with { |req| form_of(req).sort == [%w[AnnounceUrl https://example.com/bye.xml], %w[Status completed]] }
             .to_return(status: 200, body: { sid: conference_sid, status: 'completed' }.to_json, headers: json)

      conference = client.conferences.end_conference(conference_sid, announce_url: 'https://example.com/bye.xml')

      expect(stub).to have_been_requested.once
      expect(conference.status).to eq('completed')
    end

    it 'rejects an unknown field' do
      expect { client.conferences.update(conference_sid, wait_url: 'x') }.to raise_error(ArgumentError, /wait_url/)
    end
  end

  describe 'conferences.update_participant' do
    it 'sends the hold, announce and exit controls' do
      expected = [%w[Hold true], %w[HoldUrl https://example.com/hold.xml], %w[HoldMethod POST],
                  %w[AnnounceUrl https://example.com/ann.mp3], %w[AnnounceMethod GET],
                  %w[BeepOnExit false], %w[EndConferenceOnExit true]]
      stub = stub_request(:post, "#{base_url}#{api_path('Conferences', conference_sid, 'Participants', call_sid)}")
             .with { |req| form_of(req).sort == expected.sort }
             .to_return(status: 200, body: { call_sid: call_sid, hold: true }.to_json, headers: json)

      participant = client.conferences.update_participant(
        conference_sid, call_sid,
        hold: true, hold_url: 'https://example.com/hold.xml', hold_method: 'POST',
        announce_url: 'https://example.com/ann.mp3', announce_method: 'GET',
        beep_on_exit: false, end_conference_on_exit: true
      )

      expect(stub).to have_been_requested.once
      expect(participant.call_sid).to eq(call_sid)
    end
  end

  describe 'conferences.create_participant' do
    it 'sends the recording, conference and detection fields with their wire names' do
      expected = [
        %w[From +14155550101], %w[To +14155550100], %w[Beep onEnter],
        %w[WaitUrl https://example.com/wait.xml], %w[WaitMethod GET], %w[MaxParticipants 10],
        %w[Record true], %w[RecordingChannels dual], %w[RecordingTrack inbound],
        %w[RecordingStatusCallback https://example.com/rec], %w[RecordingStatusCallbackMethod GET],
        %w[Trim do-not-trim], %w[ConferenceRecord record-from-start], %w[ConferenceTrim trim-silence],
        %w[ConferenceRecordingStatusCallback https://example.com/crec],
        %w[ConferenceRecordingStatusCallbackMethod POST],
        %w[ConferenceRecordingStatusCallbackEvent in-progress],
        %w[ConferenceRecordingStatusCallbackEvent completed],
        %w[MachineDetection DetectMessageEnd], %w[MachineDetectionTimeout 20],
        %w[MachineDetectionSpeechThreshold 2400], %w[MachineDetectionSpeechEndThreshold 1200],
        %w[MachineDetectionSilenceTimeout 5000], %w[AmdStatusCallback https://example.com/amd],
        %w[AmdStatusCallbackMethod POST]
      ]
      stub = stub_request(:post, "#{base_url}#{api_path('Conferences', conference_sid, 'Participants')}")
             .with { |req| form_of(req).sort == expected.sort }
             .to_return(status: 201, body: { call_sid: call_sid }.to_json, headers: json)

      client.conferences.create_participant(
        conference_sid,
        from: '+14155550101', to: '+14155550100',
        beep: 'onEnter', wait_url: 'https://example.com/wait.xml', wait_method: 'GET', max_participants: 10,
        record: true, recording_channels: 'dual', recording_track: 'inbound',
        recording_status_callback: 'https://example.com/rec', recording_status_callback_method: 'GET',
        trim: 'do-not-trim', conference_record: 'record-from-start', conference_trim: 'trim-silence',
        conference_recording_status_callback: 'https://example.com/crec',
        conference_recording_status_callback_method: 'POST',
        conference_recording_status_callback_event: %w[in-progress completed],
        machine_detection: 'DetectMessageEnd', machine_detection_timeout: 20,
        machine_detection_speech_threshold: 2400, machine_detection_speech_end_threshold: 1200,
        machine_detection_silence_timeout: 5000, amd_status_callback: 'https://example.com/amd',
        amd_status_callback_method: 'POST'
      )

      expect(stub).to have_been_requested.once
    end
  end

  describe 'recordings.get_audio' do
    let(:recording_sid) { "RE#{'c' * 32}" }

    it 'sends RequestedChannels as a query parameter' do
      stub = stub_request(:get, "#{base_url}#{api_path('Recordings', recording_sid, suffix: '.wav')}")
             .with(query: { 'RequestedChannels' => '1' })
             .to_return(status: 200, body: 'RIFF', headers: { 'Content-Type' => 'audio/x-wav' })

      audio = client.recordings.get_audio(recording_sid, requested_channels: 1)

      expect(stub).to have_been_requested.once
      expect(audio.content).to eq('RIFF')
    end

    it 'sends no query string without requested_channels' do
      stub = stub_request(:get, "#{base_url}#{api_path('Recordings', recording_sid, suffix: '.wav')}")
             .with { |req| req.uri.query.nil? }
             .to_return(status: 200, body: 'RIFF', headers: { 'Content-Type' => 'audio/x-wav' })

      client.recordings.get_audio(recording_sid)

      expect(stub).to have_been_requested.once
    end
  end

  describe 'calls.start_recording' do
    let(:recording_sid) { "RE#{'9' * 32}" }

    it 'sends Trim on the recording-create request' do
      stub = stub_request(:post, "#{base_url}#{api_path('Calls', call_sid, 'Recordings')}")
             .with { |req| form_of(req) == [%w[Trim trim-silence]] }
             .to_return(status: 201, body: { sid: recording_sid }.to_json, headers: json)

      recording = client.calls.start_recording(call_sid, trim: 'trim-silence')

      expect(stub).to have_been_requested.once
      expect(recording.sid).to eq(recording_sid)
    end

    it 'sends the do-not-trim spelling the contract declares as the REST default' do
      stub = stub_request(:post, "#{base_url}#{api_path('Calls', call_sid, 'Recordings')}")
             .with { |req| form_of(req) == [%w[Trim do-not-trim]] }
             .to_return(status: 201, body: { sid: recording_sid }.to_json, headers: json)

      client.calls.start_recording(call_sid, trim: 'do-not-trim')

      expect(stub).to have_been_requested.once
    end

    it 'omits Trim when none is given' do
      stub = stub_request(:post, "#{base_url}#{api_path('Calls', call_sid, 'Recordings')}")
             .with { |req| form_of(req).none? { |k, _| k == 'Trim' } }
             .to_return(status: 201, body: { sid: recording_sid }.to_json, headers: json)

      client.calls.start_recording(call_sid)

      expect(stub).to have_been_requested.once
    end
  end

  describe 'incoming_phone_numbers' do
    let(:pn_sid) { "PN#{'d' * 32}" }

    it 'sends VoiceCallerIdLookup on create and update' do
      create = stub_request(:post, "#{base_url}#{api_path('IncomingPhoneNumbers')}")
               .with(body: { 'PhoneNumber' => '+18029886911', 'VoiceCallerIdLookup' => 'true' })
               .to_return(status: 201, body: { sid: pn_sid, voice_caller_id_lookup: true }.to_json, headers: json)
      update = stub_request(:post, "#{base_url}#{api_path('IncomingPhoneNumbers', pn_sid)}")
               .with(body: { 'VoiceCallerIdLookup' => 'false' })
               .to_return(status: 200, body: { sid: pn_sid, voice_caller_id_lookup: false }.to_json, headers: json)

      expect(client.incoming_phone_numbers.create(phone_number: '+18029886911',
                                                  voice_caller_id_lookup: true).voice_caller_id_lookup).to be(true)
      expect(client.incoming_phone_numbers.update(pn_sid, voice_caller_id_lookup: false)
                   .voice_caller_id_lookup).to be(false)
      expect(create).to have_been_requested.once
      expect(update).to have_been_requested.once
    end

    it 'gives the typed creates the full create body' do
      body = { 'PhoneNumber' => '+18029886911', 'SmsUrl' => 'https://example.com/sms',
               'SmsApplicationSid' => "AP#{'e' * 32}", 'StatusCallback' => 'https://example.com/s',
               'VoiceFallbackUrl' => 'https://example.com/f', 'VoiceCallerIdLookup' => 'true' }
      %w[Local Mobile TollFree].each do |kind|
        stub_request(:post, "#{base_url}#{api_path('IncomingPhoneNumbers', kind)}")
          .with(body: body)
          .to_return(status: 201, body: { sid: pn_sid }.to_json, headers: json)
      end
      kwargs = { phone_number: '+18029886911', sms_url: 'https://example.com/sms',
                 sms_application_sid: "AP#{'e' * 32}", status_callback: 'https://example.com/s',
                 voice_fallback_url: 'https://example.com/f', voice_caller_id_lookup: true }

      %i[create_local create_mobile create_toll_free].each do |method|
        expect(client.incoming_phone_numbers.public_send(method, **kwargs).sid).to eq(pn_sid)
      end
    end

    it 'decodes subresource_uris' do
      stub_request(:get, "#{base_url}#{api_path('IncomingPhoneNumbers', pn_sid)}")
        .to_return(status: 200, body: { sid: pn_sid, subresource_uris: { 'assigned_add_ons' => '/x' } }.to_json,
                   headers: json)

      expect(client.incoming_phone_numbers.get(pn_sid).subresource_uris).to eq('assigned_add_ons' => '/x')
    end
  end

  describe 'accounts.update' do
    it 'sends the RetentionBackupEnabled extension' do
      stub = stub_request(:post, "#{base_url}/2010-04-01/Accounts/#{account_sid}.json")
             .with(body: { 'RetentionBackupEnabled' => 'true' })
             .to_return(status: 200, body: { sid: account_sid }.to_json, headers: json)

      client.accounts.update(retention_backup_enabled: true)

      expect(stub).to have_been_requested.once
    end
  end

  describe 'AdvancedOptOut' do
    let(:service_sid) { "MG#{'1' * 32}" }

    it 'is sent on Messaging Service create and update' do
      create = stub_request(:post, 'https://voiceml.example.test/v1/Services')
               .with(body: { 'FriendlyName' => 'Alerts', 'AdvancedOptOut' => 'true' })
               .to_return(status: 201, body: { sid: service_sid, advanced_opt_out: true }.to_json, headers: json)
      update = stub_request(:post, "https://voiceml.example.test/v1/Services/#{service_sid}")
               .with(body: { 'AdvancedOptOut' => 'false' })
               .to_return(status: 200, body: { sid: service_sid, advanced_opt_out: false }.to_json, headers: json)

      expect(client.messaging_v1.services.create(friendly_name: 'Alerts', advanced_opt_out: true)
                   .advanced_opt_out).to be(true)
      expect(client.messaging_v1.services.update(service_sid, advanced_opt_out: false).advanced_opt_out).to be(false)
      expect(create).to have_been_requested.once
      expect(update).to have_been_requested.once
    end

    it 'is accepted by the shared Conversations service create' do
      stub = stub_request(:post, 'https://voiceml.example.test/v1/Services')
             .with(body: { 'FriendlyName' => 'Chat', 'AdvancedOptOut' => 'true' })
             .to_return(status: 201, body: { sid: "IS#{'2' * 32}" }.to_json, headers: json)

      client.conversations_v1.services.create(friendly_name: 'Chat', advanced_opt_out: true)

      expect(stub).to have_been_requested.once
    end
  end

  describe 'Page and PageToken on the v1/v2 lists' do
    let(:conversation_sid) { "CH#{'3' * 32}" }
    let(:chat_service_sid) { "IS#{'4' * 32}" }

    {
      '/v1/Alerts' => lambda(&:monitor_alerts),
      '/v1/IpRecords' => ->(c) { c.voice_v1.ip_records },
      '/v1/SourceIpMappings' => ->(c) { c.voice_v1.source_ip_mappings },
      '/v1/ByocTrunks' => ->(c) { c.voice_v1.byoc_trunks },
      '/v1/ConnectionPolicies' => ->(c) { c.voice_v1.connection_policies },
      '/v1/Conversations' => ->(c) { c.conversations_v1.conversations },
      '/v1/Roles' => ->(c) { c.conversations_v1.roles },
      '/v1/Users' => ->(c) { c.conversations_v1.users },
      '/v1/Credentials' => ->(c) { c.conversations_v1.credentials },
      '/v1/Services' => ->(c) { c.conversations_v1.services },
      '/v1/ParticipantConversations' => ->(c) { c.conversations_v1.participant_conversations },
      '/v1/Voice/Countries' => ->(c) { c.pricing.v1.voice.countries },
      '/v1/Messaging/Countries' => ->(c) { c.pricing.v1.messaging.countries },
      '/v1/PhoneNumbers/Countries' => ->(c) { c.pricing.v1.phone_numbers.countries },
      '/v2/Voice/Countries' => ->(c) { c.pricing.v2.voice.countries },
      '/v2/Trunking/Countries' => ->(c) { c.pricing.v2.trunking.countries }
    }.each do |list_path, resource|
      it "forwards page and page_token on GET #{list_path}" do
        stub = stub_request(:get, %r{\Ahttps://[^/]+#{Regexp.escape(list_path)}\?})
               .with(query: { 'PageSize' => '5', 'Page' => '2', 'PageToken' => 'PT1' })
               .to_return(status: 200, body: { meta: { page: 2, page_size: 5 } }.to_json, headers: json)

        resource.call(client).list(page_size: 5, page: 2, page_token: 'PT1')

        expect(stub).to have_been_requested.once
      end
    end

    it 'forwards them on the nested Conversation and Service lists' do
      stub = stub_request(:get, %r{\Ahttps://[^/]+/v1/})
             .with(query: hash_including('Page' => '1', 'PageToken' => 'PT9'))
             .to_return(status: 200, body: { meta: {} }.to_json, headers: json)
      conversations = client.conversations_v1.conversations
      scope = client.conversations_v1.services.scope(chat_service_sid)

      conversations.list_messages(conversation_sid, page: 1, page_token: 'PT9')
      conversations.list_participants(conversation_sid, page: 1, page_token: 'PT9')
      conversations.list_webhooks(conversation_sid, page: 1, page_token: 'PT9')
      conversations.list_message_receipts(conversation_sid, "IM#{'5' * 32}", page: 1, page_token: 'PT9')
      scope.list_bindings(page: 1, page_token: 'PT9')
      scope.list_conversations(page: 1, page_token: 'PT9')
      scope.list_roles(page: 1, page_token: 'PT9')
      scope.list_users(page: 1, page_token: 'PT9')

      expect(stub).to have_been_requested.times(8)
    end
  end

  describe 'response models' do
    it 'decodes Application.public_application_connect_enabled, null included' do
      expect(VoiceML::Application.from_hash('public_application_connect_enabled' => false)
               .public_application_connect_enabled).to be(false)
      expect(VoiceML::Application.from_hash('public_application_connect_enabled' => nil)
               .public_application_connect_enabled).to be_nil
    end

    it 'decodes the all-null Pricing PhoneNumber country as nils' do
      stub_request(:get, "#{base_url}/v1/PhoneNumbers/Countries/ZZ")
        .to_return(status: 200, body: { country: nil, iso_country: nil, phone_number_prices: nil,
                                        price_unit: nil, url: nil }.to_json, headers: json)

      country = client.pricing.v1.phone_numbers.countries.fetch('ZZ')

      expect([country.country, country.iso_country, country.phone_number_prices,
              country.price_unit, country.url]).to all(be_nil)
    end

    it 'still decodes Pricing PhoneNumber prices when present' do
      country = VoiceML::PricingPhoneNumberCountry.from_hash(
        'iso_country' => 'US', 'phone_number_prices' => [{ 'number_type' => 'local', 'base_price' => '1.15' }]
      )

      expect(country.phone_number_prices.map(&:number_type)).to eq(['local'])
    end

    # Every [T, "null"] response property in the vendored contract must decode
    # to nil, and every boolean must keep `false`, on every modelled schema.
    it 'decodes every nullable response property to nil and keeps false booleans' do
      aliases = { 'MonitorV1Alert' => 'MonitorAlert', 'SipAuthDomainMapping' => 'SipDomainMapping',
                  'SipAuthDomainMappingList' => 'SipAuthMappingList' }
      checked = 0
      gaps = []
      fixture['components']['schemas'].each do |name, schema|
        class_name = aliases.fetch(name, name)
        next unless VoiceML.const_defined?(class_name, false)

        klass = VoiceML.const_get(class_name, false)
        schema.fetch('properties', {}).each do |prop, prop_schema|
          types = Array(prop_schema['type'])
          next unless klass.method_defined?(prop)

          if types.include?('null')
            checked += 1
            value = klass.from_hash(prop => nil).public_send(prop)
            gaps << "#{name}.#{prop} null => #{value.inspect}" unless value.nil?
          end
          if types.include?('boolean')
            value = klass.from_hash(prop => false).public_send(prop)
            gaps << "#{name}.#{prop} false => #{value.inspect}" unless value == false
          end
        end
      end

      expect(gaps).to eq([])
      expect(checked).to be > 600
    end
  end

  describe 'Idempotency-Key' do
    let(:created) { { sid: call_sid, status: 'queued' }.to_json }

    def stub_create_call
      stub_request(:post, "#{base_url}#{api_path('Calls')}").to_return(status: 201, body: created, headers: json)
    end

    def create_call(api = client)
      api.calls.create(to: '+14155550100', from: '+14155550101', url: 'https://example.com/twiml')
    end

    it 'sends the header on POSTs inside the block only' do
      stub_create_call

      result = client.with_idempotency_key('op-1') { |c| create_call(c).sid }
      create_call

      expect(result).to eq(call_sid)
      expect(a_request(:post, "#{base_url}#{api_path('Calls')}")
               .with(headers: { 'Idempotency-Key' => 'op-1' })).to have_been_made.once
      expect(a_request(:post, "#{base_url}#{api_path('Calls')}")
               .with { |req| !req.headers.key?('Idempotency-Key') }).to have_been_made.once
    end

    it 'never sends it on GET, on /v1 POSTs or on the SIP Domain recording update' do
      domain_sid = "SD#{'6' * 32}"
      get = stub_request(:get, "#{base_url}#{api_path('Calls', call_sid)}")
            .to_return(status: 200, body: created, headers: json)
      ip = stub_request(:post, "#{base_url}/v1/IpRecords")
           .to_return(status: 201, body: { sid: "IL#{'7' * 32}" }.to_json, headers: json)
      recording = stub_request(:post, "#{base_url}#{api_path('SIP', 'Domains', domain_sid, 'Recording')}")
                  .to_return(status: 200, body: { mode: 'do-not-record' }.to_json, headers: json)

      client.with_idempotency_key('op-2') do |c|
        c.calls.get(call_sid)
        c.voice_v1.ip_records.create(ip_address: '203.0.113.7')
        c.sip.domains.update_recording(domain_sid, mode: 'do-not-record')
      end

      [get, ip, recording].each { |stub| expect(stub).to have_been_requested.once }
      expect(a_request(:any, /voiceml\.example\.test/).with { |req| req.headers.key?('Idempotency-Key') })
        .not_to have_been_made
    end

    it 'restores the outer key after a nested block and after an exception' do
      stub_create_call

      client.with_idempotency_key('outer') do |c|
        c.with_idempotency_key('inner') { create_call(c) }
        expect { c.with_idempotency_key('boom') { raise 'stop' } }.to raise_error(RuntimeError, 'stop')
        create_call(c)
      end
      create_call

      %w[inner outer].each do |key|
        expect(a_request(:post, "#{base_url}#{api_path('Calls')}").with(headers: { 'Idempotency-Key' => key }))
          .to have_been_made.once
      end
      expect(a_request(:post, "#{base_url}#{api_path('Calls')}").with(headers: { 'Idempotency-Key' => 'boom' }))
        .not_to have_been_made
    end

    it 'keeps the key local to the thread and the client' do
      stub_create_call
      other = VoiceML::Client.new(account_sid: account_sid, api_key: api_key, base_url: base_url)

      client.with_idempotency_key('mine') do
        Thread.new { create_call }.join
        create_call(other)
      end

      expect(a_request(:post, "#{base_url}#{api_path('Calls')}").with { |req| req.headers.key?('Idempotency-Key') })
        .not_to have_been_made
    end

    it 'rejects an empty, multi-line or non-String key and a missing block' do
      ['', "a\nb", :sym, nil].each do |key|
        expect { client.with_idempotency_key(key) { nil } }.to raise_error(ArgumentError, /idempotency key/)
      end
      expect { client.with_idempotency_key('k') }.to raise_error(ArgumentError, /block/)
    end

    it 'does not make a POST retryable on 5xx' do
      stub = stub_request(:post, "#{base_url}#{api_path('Calls')}").to_return(status: 503, body: '{}', headers: json)

      expect { client.with_idempotency_key('op-3') { |c| create_call(c) } }.to raise_error(VoiceML::ApiError)
      expect(stub).to have_been_requested.once
    end

    it 'matches the operations the contract declares the header on' do
      transport = VoiceML::Transport.new(account_sid: account_sid, api_key: api_key, base_url: base_url)
      mismatches = []
      transport.with_idempotency_key('k') do
        fixture['paths'].each do |path, item|
          next unless item['post']

          params = item.fetch('parameters', []) + item['post'].fetch('parameters', [])
          declared = params.any? do |param|
            ref = param['$ref']
            resolved = ref ? fixture.dig('components', 'parameters', ref.split('/').last) : param
            resolved['in'] == 'header' && resolved['name'] == 'Idempotency-Key'
          end
          concrete = path.gsub(/\{[^}]+\}/, 'X1')
          sent = !transport.send(:idempotency_key_for, 'POST', URI.join(base_url, concrete)).nil?
          mismatches << path unless sent == declared
        end
      end

      expect(mismatches).to eq([])
    end
  end
end
