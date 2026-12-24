# frozen_string_literal: true

require 'spec_helper'
require 'digest'

# Wire-shape tests for the canonical 0.9.13 SIP Credential provisioning-code
# VoiceML extension, including its exact form body and optional idempotency key.
RSpec.describe 'VoiceML v0.9.13 — canonical 0.9.13 contract' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:api_key)     { 'secret-key-1234' }
  let(:base_url)    { 'https://voiceml.example.test' }
  let(:client)      { VoiceML::Client.new(account_sid: account_sid, api_key: api_key, base_url: base_url) }
  let(:json)        { { 'Content-Type' => 'application/json' } }
  let(:cl_sid)      { "CL#{'2' * 32}" }
  let(:cr_sid)      { "CR#{'3' * 32}" }
  let(:pg_sid)      { "PG#{'7' * 32}" }

  def fixture_path
    File.join(__dir__, 'fixtures/voiceml-openapi.json')
  end

  def fixture
    @fixture ||= JSON.parse(File.read(fixture_path))
  end

  def provision_code_path
    "/2010-04-01/Accounts/#{account_sid}/SIP/CredentialLists/#{cl_sid}/Credentials/#{cr_sid}/ProvisionCodes.json"
  end

  def provision_code_body
    { sid: pg_sid, code: 'AB23-CDEF', expires_at: '2027-01-21T10:00:00Z' }.to_json
  end

  describe 'version and fixture' do
    it 'reports 0.9.20 and vendors the canonical contract with public base URLs' do
      expect(VoiceML::VERSION).to eq('0.9.20')
      expect(fixture.dig('info', 'version')).to eq('0.9.20')
      expect(Gem::Specification.load(File.expand_path('../voiceml.gemspec', __dir__)).version.to_s).to eq('0.9.20')
      expect(fixture.dig('info', 'contact', 'url')).to eq('https://voiceml.voicetel.com')
      expect(fixture.dig('servers', 0, 'url')).to eq('https://voiceml.voicetel.com')
      expect(File.read(fixture_path)).not_to include('__VOICEML_BASE_URL__')
      expect(Digest::SHA256.file(fixture_path).hexdigest)
        .to eq('d1db8af1c775f0d4820dc42275024baf17533f60e616cb04aa92a5752fbf0260')
    end

    it 'declares the provisioning operation and SipProvisionCode response schema' do
      path = '/2010-04-01/Accounts/{AccountSid}/SIP/CredentialLists/{CredentialListSid}/' \
             'Credentials/{Sid}/ProvisionCodes.json'
      operation = fixture.dig('paths', path, 'post')
      schema = fixture.dig('components', 'schemas', 'SipProvisionCode')

      expect(fixture['paths'].length).to eq(202)
      expect(operation['operationId']).to eq('sip_credentials.provision_codes.create')
      expect(operation.dig('requestBody', 'required')).to be(true)
      expect(operation.dig('requestBody', 'content', 'application/x-www-form-urlencoded', 'schema', 'properties'))
        .to have_key('Domain')
      expect(operation['parameters']).to include('$ref' => '#/components/parameters/IdempotencyKey')
      expect(operation.dig('responses', '201', 'content', 'application/json', 'schema'))
        .to eq('$ref' => '#/components/schemas/SipProvisionCode')
      expect(schema['required']).to eq(%w[sid code expires_at])
      expect(schema.dig('properties', 'sid', 'pattern')).to eq('^PG[0-9a-f]{32}$')
      expect(schema.dig('properties', 'code', 'example')).to eq('AB23-CDEF')
      expect(schema.dig('properties', 'code', 'pattern')).to eq('^[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$')
      expect(schema.dig('properties', 'code', 'minLength')).to eq(9)
      expect(schema.dig('properties', 'code', 'maxLength')).to eq(9)
      expect(schema.dig('properties', 'expires_at', 'format')).to eq('date-time')
    end
  end

  describe 'SIP Credential provisioning codes' do
    it 'POSTs only Domain with the scoped idempotency key and decodes the 201 response' do
      request = stub_request(:post, "#{base_url}#{provision_code_path}")
                .with(body: { 'Domain' => 'acme' }, headers: { 'Idempotency-Key' => 'mint-1' })
                .to_return(status: 201, body: provision_code_body, headers: json)

      code = client.with_idempotency_key('mint-1') do |c|
        c.sip.credential_lists.create_provision_code(cl_sid, cr_sid, domain: 'acme')
      end

      expect(request).to have_been_requested.once
      expect(code).to be_a(VoiceML::SipProvisionCode)
      expect(code.sid).to eq(pg_sid)
      expect(code.code).to eq('AB23-CDEF')
      expect(code.expires_at).to eq('2027-01-21T10:00:00Z')
    end

    it 'passes a full vml.voice.tel domain without an idempotency key by default' do
      request = stub_request(:post, "#{base_url}#{provision_code_path}")
                .with do |req|
                  URI.decode_www_form(req.body) == [['Domain', 'acme.vml.voice.tel']] &&
                    !req.headers.key?('Idempotency-Key')
                end
                .to_return(status: 201, body: provision_code_body, headers: json)

      code = client.sip.credential_lists.create_provision_code(
        cl_sid, cr_sid, domain: 'acme.vml.voice.tel'
      )

      expect(code.code).to eq('AB23-CDEF')
      expect(request).to have_been_requested.once
    end

    it 'requires domain before making a request' do
      expect do
        client.sip.credential_lists.create_provision_code(cl_sid, cr_sid)
      end.to raise_error(ArgumentError, /missing keyword: :domain/)
    end
  end
end
