# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'canonical Twilio-product pagination links' do
  let(:client) { VoiceML::Client.new(account_sid: ACCOUNT_SID, api_key: API_KEY) }

  def page_body(key, item, next_page_url)
    {
      key => [item],
      'meta' => {
        'page' => next_page_url.nil? ? 1 : 0,
        'page_size' => 1,
        'key' => key,
        'next_page_url' => next_page_url
      }
    }.to_json
  end

  def stub_page(configured_base, path, query, key, item, next_page_url)
    stub_request(:get, "#{configured_base}#{path}?#{query}")
      .with(basic_auth: [ACCOUNT_SID, API_KEY])
      .to_return(status: 200, body: page_body(key, item, next_page_url),
                 headers: { 'Content-Type' => 'application/json' })
  end

  [
    {
      family: 'Voice v1',
      resource: ->(c) { c.voice_v1.connection_policies },
      configured_base: 'https://voiceml.voicetel.com',
      canonical_host: 'voice.twilio.com',
      path: '/v1/ConnectionPolicies', key: 'connection_policies',
      token: 'PANY00000000000000000000000000000001',
      items: [{ 'sid' => 'NY00000000000000000000000000000001' },
              { 'sid' => 'NY00000000000000000000000000000002' }]
    },
    {
      family: 'Monitor v1',
      resource: ->(c) { c.monitor_alerts },
      configured_base: 'https://voiceml.voicetel.com',
      canonical_host: 'monitor.twilio.com',
      path: '/v1/Alerts', key: 'alerts',
      token: 'PTNO00000000000000000000000000000001',
      items: [{ 'sid' => 'NO00000000000000000000000000000001' },
              { 'sid' => 'NO00000000000000000000000000000002' }]
    },
    {
      family: 'Pricing v1',
      resource: ->(c) { c.pricing.v1.voice.countries },
      configured_base: 'https://voiceml.voicetel.com',
      canonical_host: 'pricing.twilio.com',
      path: '/v1/Voice/Countries', key: 'countries',
      token: 'DNUS',
      items: [{ 'iso_country' => 'US', 'country' => 'United States' },
              { 'iso_country' => 'CA', 'country' => 'Canada' }]
    },
    {
      family: 'Messaging v1',
      resource: ->(c) { c.messaging_v1.services },
      configured_base: 'https://messaging.voicetel.com',
      canonical_host: 'messaging.twilio.com',
      path: '/v1/Services', key: 'services',
      token: 'PTMG00000000000000000000000000000001',
      items: [{ 'sid' => 'MG00000000000000000000000000000001' },
              { 'sid' => 'MG00000000000000000000000000000002' }]
    },
    {
      family: 'Conversations v1',
      resource: ->(c) { c.conversations_v1.conversations },
      configured_base: 'https://conversations.voicetel.com',
      canonical_host: 'conversations.twilio.com',
      path: '/v1/Conversations', key: 'conversations',
      token: 'PTeyJrZXkiOiJDSCthYi9jIn0%3D',
      items: [{ 'sid' => 'CH00000000000000000000000000000001' },
              { 'sid' => 'CH00000000000000000000000000000002' }]
    }
  ].each do |product|
    it "follows #{product[:family]}'s canonical link on the configured product origin" do
      resource = product[:resource].call(client)
      path = product[:path]
      key = product[:key]
      continuation_query = "PageSize=1&PageToken=#{product[:token]}&Page=1"
      canonical_link = "https://#{product[:canonical_host]}#{path}?#{continuation_query}"
      configured_base = product[:configured_base]

      first_request = stub_page(configured_base, path, 'PageSize=1', key,
                                product[:items].first, canonical_link)
      second_request = stub_request(:get, "#{configured_base}#{path}?#{continuation_query}")
                       .with(basic_auth: [ACCOUNT_SID, API_KEY])
                       .to_return(status: 200,
                                  body: page_body(key, product[:items].last, nil),
                                  headers: { 'Content-Type' => 'application/json' })

      # WebMock normalizes query order/escaping in its recorder. Assert the
      # exact URL at the hand-off to Transport, before that normalization.
      rewritten = resource.send(:page_url, canonical_link, absolute: true)
      expect(rewritten).to eq("#{configured_base}#{path}?#{continuation_query}")

      collected = []
      resource.each_page(resource.list(page_size: 1)) { |item| collected << item }

      expect(collected.map(&:to_h)).to eq(product[:items])
      expect(first_request).to have_been_requested.once
      expect(second_request).to have_been_requested.once
      expect(a_request(:get, canonical_link)).not_to have_been_requested
    end
  end

  it 'does not exchange the Messaging and Conversations aliases on their identical Services path' do
    messaging_page = VoiceML::MessagingServiceList.new(
      'meta' => { 'next_page_url' => 'https://conversations.twilio.com/v1/Services?PageSize=1&PageToken=PTMG1&Page=1' }
    )
    conversations_page = VoiceML::ConversationsV1ServiceList.new(
      'meta' => { 'next_page_url' => 'https://messaging.twilio.com/v1/Services?PageSize=1&PageToken=PTIS1&Page=1' }
    )

    expect { client.messaging_v1.services.next_page(messaging_page) }
      .to raise_error(VoiceML::ConnectionError, /configured product origin/)
    expect { client.conversations_v1.services.next_page(conversations_page) }
      .to raise_error(VoiceML::ConnectionError, /configured product origin/)
  end

  it 'refuses an unknown host without making a request' do
    hostile_link = 'https://evil.example.com/v1/Alerts?PageSize=1&PageToken=PTNO1&Page=1'
    page = VoiceML::MonitorAlertList.new('meta' => { 'next_page_url' => hostile_link })

    expect { client.monitor_alerts.next_page(page) }
      .to raise_error(VoiceML::ConnectionError, /configured product origin/)
    expect(a_request(:get, hostile_link)).not_to have_been_requested
  end

  it 'refuses credentials, a non-HTTPS scheme, or a non-default port on a canonical host' do
    [
      'https://attacker@voice.twilio.com/v1/IpRecords?PageSize=1&Page=1',
      'http://voice.twilio.com/v1/IpRecords?PageSize=1&Page=1',
      'https://voice.twilio.com:8443/v1/IpRecords?PageSize=1&Page=1'
    ].each do |link|
      page = VoiceML::VoiceV1IpRecordList.new('meta' => { 'next_page_url' => link })
      expect { client.voice_v1.ip_records.next_page(page) }
        .to raise_error(VoiceML::ConnectionError, /configured product origin|absolute next_page_url|invalid next-page/)
    end
  end
end
