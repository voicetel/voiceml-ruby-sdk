# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'current OpenAPI operations and fields' do
  let(:client) { VoiceML::Client.new(account_sid: ACCOUNT_SID, api_key: API_KEY) }
  let(:json_headers) { { 'Content-Type' => 'application/json' } }
  let(:call_sid) { "CA#{'a' * 32}" }

  describe 'Keys CRUD' do
    let(:key_sid) { "SK#{'a' * 32}" }
    let(:key_path) { accounts_path('Keys') }
    let(:key_item_path) { accounts_path('Keys', key_sid) }
    let(:key_body) do
      { sid: key_sid, friendly_name: 'signing', date_created: 'Mon, 13 Jun 2016 22:50:08 +0000',
        date_updated: 'Mon, 13 Jun 2016 22:50:08 +0000' }
    end

    it 'lists, creates, fetches, updates and deletes keys with typed models' do
      list_request = stub_request(:get, "#{base_url}#{key_path}")
                     .with(query: { 'Page' => '2', 'PageSize' => '1', 'PageToken' => 'PTkey-1' })
                     .to_return(status: 200, body: { keys: [key_body], page: 2, page_size: 1,
                                                     uri: key_path }.to_json, headers: json_headers)
      create_request = stub_request(:post, "#{base_url}#{key_path}")
                       .with(body: { 'FriendlyName' => 'signing' })
                       .to_return(status: 201, body: key_body.merge(secret: 'one-time-secret').to_json,
                                  headers: json_headers)
      fetch_request = stub_request(:get, "#{base_url}#{key_item_path}")
                      .to_return(status: 200, body: key_body.to_json, headers: json_headers)
      update_request = stub_request(:post, "#{base_url}#{key_item_path}")
                       .with(body: { 'FriendlyName' => 'renamed' })
                       .to_return(status: 200, body: key_body.merge(friendly_name: 'renamed').to_json,
                                  headers: json_headers)
      delete_request = stub_request(:delete, "#{base_url}#{key_item_path}")
                       .to_return(status: 204, body: '')

      page = client.keys.list(page: 2, page_size: 1, page_token: 'PTkey-1')
      created = client.keys.create(friendly_name: 'signing')
      fetched = client.keys.fetch(key_sid)
      updated = client.keys.update(key_sid, friendly_name: 'renamed')
      deleted = client.keys.delete(key_sid)

      expect(page).to be_a(VoiceML::KeyList)
      expect(page.keys.first).to be_a(VoiceML::Key)
      expect(created).to be_a(VoiceML::NewKey)
      expect(created.secret).to eq('one-time-secret')
      expect(created.inspect).not_to include('one-time-secret')
      expect(created.to_s).not_to include('one-time-secret')
      expect(fetched.sid).to eq(key_sid)
      expect(updated.friendly_name).to eq('renamed')
      expect(deleted).to be_nil
      [list_request, create_request, fetch_request, update_request, delete_request].each do |request|
        expect(request).to have_been_requested.once
      end
    end
  end

  describe 'current Call fields and user-defined messages' do
    it 'sends CallerDisplayName and ClientNotificationUrl and decodes StirVerstat' do
      request = stub_request(:post, "#{base_url}#{accounts_path('Calls')}")
                .with(body: {
                        'To' => '+16313530000', 'From' => '+18029886911',
                        'CallerDisplayName' => 'Example Caller',
                        'ClientNotificationUrl' => 'https://example.com/client-notification'
                      })
                .to_return(status: 201,
                           body: { sid: call_sid, account_sid: ACCOUNT_SID, status: 'queued',
                                   stir_verstat: 'TN-Validation-Passed-A' }.to_json,
                           headers: json_headers)

      call = client.calls.create(to: '+16313530000', from: '+18029886911',
                                 caller_display_name: 'Example Caller',
                                 client_notification_url: 'https://example.com/client-notification')

      expect(call.stir_verstat).to eq('TN-Validation-Passed-A')
      expect(request).to have_been_requested.once
    end

    it 'requires Content and sends the complete UserDefinedMessage body' do
      expect { client.calls.send_user_defined_message(call_sid) }
        .to raise_error(ArgumentError, /missing keyword: :content/)

      request = stub_request(:post, "#{base_url}#{accounts_path('Calls', call_sid, 'UserDefinedMessages')}")
                .with(body: { 'Content' => '{"message":"hello"}', 'IdempotencyKey' => 'udm-1' })
                .to_return(status: 201,
                           body: { sid: "KX#{'a' * 32}", account_sid: ACCOUNT_SID,
                                   call_sid: call_sid }.to_json,
                           headers: json_headers)

      message = client.calls.send_user_defined_message(call_sid, content: '{"message":"hello"}',
                                                                 idempotency_key: 'udm-1')
      expect(message).to be_a(VoiceML::UserDefinedMessage)
      expect(message.call_sid).to eq(call_sid)
      expect(request).to have_been_requested.once
    end

    it 'creates and deletes UserDefinedMessageSubscriptions' do
      subscription_sid = "ZY#{'a' * 32}"
      collection_path = accounts_path('Calls', call_sid, 'UserDefinedMessageSubscriptions')
      item_path = accounts_path('Calls', call_sid, 'UserDefinedMessageSubscriptions', subscription_sid)
      create_request = stub_request(:post, "#{base_url}#{collection_path}")
                       .with(body: { 'Callback' => 'https://example.com/udm', 'Method' => 'POST',
                                     'IdempotencyKey' => 'subscription-1' })
                       .to_return(status: 201,
                                  body: { sid: subscription_sid, account_sid: ACCOUNT_SID,
                                          call_sid: call_sid, date_created: 'Wed, 18 Dec 2019 20:02:01 +0000',
                                          uri: item_path.to_s }.to_json,
                                  headers: json_headers)
      delete_request = stub_request(:delete, "#{base_url}#{item_path}")
                       .to_return(status: 204, body: '')

      subscription = client.calls.create_user_defined_message_subscription(
        call_sid, callback: 'https://example.com/udm', method: 'POST', idempotency_key: 'subscription-1'
      )
      deleted = client.calls.delete_user_defined_message_subscription(call_sid, subscription_sid)

      expect(subscription).to be_a(VoiceML::UserDefinedMessageSubscription)
      expect(subscription.uri).to eq(item_path.to_s)
      expect(deleted).to be_nil
      expect(create_request).to have_been_requested.once
      expect(delete_request).to have_been_requested.once
    end

    it 'requires both payment callback and idempotency inputs on create and update' do
      expect { client.calls.start_payment(call_sid) }
        .to raise_error(ArgumentError, /missing keywords: :idempotency_key, :status_callback/)
      expect do
        client.calls.update_payment(call_sid, "PK#{'a' * 32}", status: 'complete')
      end.to raise_error(ArgumentError, /missing keywords: :idempotency_key, :status_callback/)
    end
  end

  describe 'current Participant fields' do
    let(:conference_sid) { "CF#{'a' * 32}" }
    let(:participant_body) do
      { call_sid: call_sid, conference_sid: conference_sid, account_sid: ACCOUNT_SID,
        coaching: true, call_sid_to_coach: "CA#{'b' * 32}" }
    end

    it 'sends coaching, client notification and time-limit fields on create' do
      request = stub_request(:post, "#{base_url}#{accounts_path('Conferences', conference_sid, 'Participants')}")
                .with(body: {
                        'From' => '+16313530000', 'To' => '+18029886911',
                        'CallSidToCoach' => "CA#{'b' * 32}", 'Coaching' => 'true',
                        'ClientNotificationUrl' => 'https://example.com/participant-notification',
                        'TimeLimit' => '60'
                      })
                .to_return(status: 201, body: participant_body.to_json, headers: json_headers)

      participant = client.conferences.create_participant(
        conference_sid, from: '+16313530000', to: '+18029886911',
                        call_sid_to_coach: "CA#{'b' * 32}", coaching: true,
                        client_notification_url: 'https://example.com/participant-notification', time_limit: 60
      )

      expect(participant.coaching).to be(true)
      expect(request).to have_been_requested.once
    end

    it 'sends coaching fields on update' do
      request = stub_request(:post,
                             "#{base_url}#{accounts_path('Conferences', conference_sid, 'Participants', call_sid)}")
                .with(body: { 'CallSidToCoach' => "CA#{'b' * 32}", 'Coaching' => 'true' })
                .to_return(status: 200, body: participant_body.to_json, headers: json_headers)

      client.conferences.update_participant(conference_sid, call_sid,
                                            call_sid_to_coach: "CA#{'b' * 32}", coaching: true)
      expect(request).to have_been_requested.once
    end
  end

  describe 'SIP Domain transfer and recording fields' do
    let(:domain_sid) { "SD#{'a' * 32}" }
    let(:domain_body) do
      { sid: domain_sid, account_sid: ACCOUNT_SID, domain_name: 'example.vml.voice.tel',
        transfer_caller_id: 'from-transferor', transfer_mode: 'sip-only' }
    end

    it 'sends transfer fields on create and update and exposes them on the model' do
      create_request = stub_request(:post, "#{base_url}#{accounts_path('SIP', 'Domains')}")
                       .with(body: { 'DomainName' => 'example.vml.voice.tel',
                                     'TransferCallerId' => 'from-transferor', 'TransferMode' => 'sip-only' })
                       .to_return(status: 201, body: domain_body.to_json, headers: json_headers)
      update_request = stub_request(:post, "#{base_url}#{accounts_path('SIP', 'Domains', domain_sid)}")
                       .with(body: { 'TransferCallerId' => 'from-transferee', 'TransferMode' => 'enable-all' })
                       .to_return(status: 200,
                                  body: domain_body.merge(transfer_caller_id: 'from-transferee',
                                                          transfer_mode: 'enable-all').to_json,
                                  headers: json_headers)

      created = client.sip.domains.create(domain_name: 'example.vml.voice.tel',
                                          transfer_caller_id: 'from-transferor', transfer_mode: 'sip-only')
      updated = client.sip.domains.update(domain_sid, transfer_caller_id: 'from-transferee',
                                                      transfer_mode: 'enable-all')

      expect(created.transfer_caller_id).to eq('from-transferor')
      expect(created.transfer_mode).to eq('sip-only')
      expect(updated.transfer_caller_id).to eq('from-transferee')
      expect(create_request).to have_been_requested.once
      expect(update_request).to have_been_requested.once
    end

    it 'fetches and updates the domain Recording resource' do
      recording_path = accounts_path('SIP', 'Domains', domain_sid, 'Recording')
      fetch_request = stub_request(:get, "#{base_url}#{recording_path}")
                      .to_return(status: 200, body: { mode: 'do-not-record', trim: 'do-not-trim' }.to_json,
                                 headers: json_headers)
      update_request = stub_request(:post, "#{base_url}#{recording_path}")
                       .with(body: { 'Mode' => 'record-from-answer-dual', 'Trim' => 'trim-silence' })
                       .to_return(status: 200,
                                  body: { mode: 'record-from-answer-dual', trim: 'trim-silence' }.to_json,
                                  headers: json_headers)

      fetched = client.sip.domains.fetch_recording(domain_sid)
      updated = client.sip.domains.update_recording(domain_sid, mode: 'record-from-answer-dual',
                                                                trim: 'trim-silence')

      expect(fetched).to be_a(VoiceML::SipDomainRecording)
      expect(fetched.mode).to eq('do-not-record')
      expect(updated.trim).to eq('trim-silence')
      expect(fetch_request).to have_been_requested.once
      expect(update_request).to have_been_requested.once
    end
  end

  describe 'Voice v1 DialingPermissions operations' do
    let(:country_body) do
      { iso_code: 'US', name: 'United States', continent: 'North America', country_codes: ['1'],
        low_risk_numbers_enabled: true, high_risk_special_numbers_enabled: false,
        high_risk_tollfraud_numbers_enabled: false, url: 'https://voice.twilio.com/v1/DialingPermissions/Countries/US',
        links: { high_risk_special_prefixes: 'https://voice.twilio.com/v1/DialingPermissions/Countries/US/HighRiskSpecialPrefixes' } }
    end

    it 'requires and sends UpdateRequest for a bulk country update' do
      expect { client.voice_v1.dialing_permissions.create_bulk_country_update }
        .to raise_error(ArgumentError, /missing keyword: :update_request/)

      update = [{ iso_code: 'US', low_risk_numbers_enabled: true,
                  high_risk_special_numbers_enabled: false,
                  high_risk_tollfraud_numbers_enabled: false }].to_json
      request = stub_request(:post, "#{base_url}/v1/DialingPermissions/BulkCountryUpdates")
                .with(body: { 'UpdateRequest' => update })
                .to_return(status: 201, body: { update_count: 1, update_request: update }.to_json,
                           headers: json_headers)

      result = client.voice_v1.dialing_permissions.create_bulk_country_update(update_request: update)
      expect(result).to be_a(VoiceML::VoiceV1DialingPermissionsCountryBulkUpdate)
      expect(result.update_count).to eq(1)
      expect(request).to have_been_requested.once
    end

    it 'lists countries with every filter and decodes the content envelope' do
      query = {
        'IsoCode' => 'US', 'Continent' => 'North America', 'CountryCode' => '1',
        'LowRiskNumbersEnabled' => 'true', 'HighRiskSpecialNumbersEnabled' => 'false',
        'HighRiskTollfraudNumbersEnabled' => 'false', 'PageSize' => '10', 'Page' => '1',
        'PageToken' => 'PTcountry-1'
      }
      request = stub_request(:get, "#{base_url}/v1/DialingPermissions/Countries")
                .with(query: query)
                .to_return(status: 200,
                           body: { content: [country_body], meta: { key: 'content', page: 1, page_size: 10 } }.to_json,
                           headers: json_headers)

      page = client.voice_v1.dialing_permissions.list_countries(
        iso_code: 'US', continent: 'North America', country_code: '1',
        low_risk_numbers_enabled: 'true', high_risk_special_numbers_enabled: 'false',
        high_risk_tollfraud_numbers_enabled: 'false', page_size: 10, page: 1, page_token: 'PTcountry-1'
      )

      expect(page).to be_a(VoiceML::VoiceV1DialingPermissionsCountryList)
      expect(page.content.first).to be_a(VoiceML::VoiceV1DialingPermissionsCountry)
      expect(page.content.first.country_codes).to eq(['1'])
      expect(request).to have_been_requested.once
    end

    it 'fetches one country and lists its high-risk special prefixes with paging' do
      country_request = stub_request(:get, "#{base_url}/v1/DialingPermissions/Countries/US")
                        .to_return(status: 200, body: country_body.to_json, headers: json_headers)
      prefix_request = stub_request(:get, "#{base_url}/v1/DialingPermissions/Countries/US/HighRiskSpecialPrefixes")
                       .with(query: { 'PageSize' => '5', 'Page' => '1', 'PageToken' => 'PTprefix-1' })
                       .to_return(status: 200,
                                  body: { content: [{ prefix: '1900' }],
                                          meta: { key: 'content', page: 1, page_size: 5 } }.to_json,
                                  headers: json_headers)

      country = client.voice_v1.dialing_permissions.fetch_country('US')
      prefixes = client.voice_v1.dialing_permissions.list_high_risk_special_prefixes(
        'US', page_size: 5, page: 1, page_token: 'PTprefix-1'
      )

      expect(country.iso_code).to eq('US')
      expect(prefixes).to be_a(VoiceML::VoiceV1DialingPermissionsHrsPrefixList)
      expect(prefixes.content.first).to be_a(VoiceML::VoiceV1DialingPermissionsHrsPrefix)
      expect(prefixes.content.first.prefix).to eq('1900')
      expect(country_request).to have_been_requested.once
      expect(prefix_request).to have_been_requested.once
    end
  end

  describe 'UsageRecord open categories' do
    let(:openapi) do
      JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
    end

    it 'declares a nullable open category and open list filters in the current contract' do
      expect(openapi.dig('info', 'version')).to eq('0.9.19')
      category = openapi.dig('components', 'schemas', 'UsageRecord', 'properties', 'category')
      expect(category['type']).to eq(%w[string null])
      expect(category).not_to have_key('enum')

      category_params = openapi['paths'].flat_map do |path, item|
        next [] unless path.include?('/Usage/Records')

        operation = item.fetch('get')
        (item.fetch('parameters', []) + operation.fetch('parameters', [])).select do |param|
          param['name'] == 'Category' && param['in'] == 'query'
        end
      end
      expect(category_params.length).to eq(9)
      category_params.each do |param|
        expect(param['schema']).to eq('type' => 'string')
      end
    end

    it 'decodes current, future, and null categories without coercion' do
      ['calleridlookups', 'sms-inbound-shortcode', 'future-category', nil].each do |category|
        record = VoiceML::UsageRecord.from_hash('category' => category)
        expect(record.category).to eq(category)
      end
    end

    it 'sends open Category filters on root and windowed lists' do
      root_path = accounts_path('Usage', 'Records')
      window_path = accounts_path('Usage', 'Records', 'AllTime')
      root_request = stub_request(:get, "#{base_url}#{root_path}")
                     .with(query: { 'Category' => 'calleridlookups' })
                     .to_return(status: 200,
                                body: { usage_records: [{ category: 'calleridlookups' }], uri: root_path }.to_json,
                                headers: json_headers)
      window_request = stub_request(:get, "#{base_url}#{window_path}")
                       .with(query: { 'Category' => 'sms-inbound-shortcode' })
                       .to_return(status: 200,
                                  body: { usage_records: [{ category: 'sms-inbound-shortcode' }],
                                          uri: window_path }.to_json,
                                  headers: json_headers)

      root = client.usage_records.list(category: 'calleridlookups')
      window = client.usage_records.list_all_time(category: 'sms-inbound-shortcode')

      expect(root.usage_records.first.category).to eq('calleridlookups')
      expect(window.usage_records.first.category).to eq('sms-inbound-shortcode')
      expect(root_request).to have_been_requested.once
      expect(window_request).to have_been_requested.once
    end
  end
end
