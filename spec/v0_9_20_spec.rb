# frozen_string_literal: true

require 'spec_helper'

# Wire-shape tests for canonical 0.9.20 SIP Credential provisioning-code
# revocation, including its empty DELETE body and canonical error decoding.
RSpec.describe 'VoiceML v0.9.20 — provisioning-code revocation' do
  let(:account_sid) { "AC#{'f' * 32}" }
  let(:base_url)    { 'https://voiceml.example.test' }
  let(:client)      { VoiceML::Client.new(account_sid: account_sid, api_key: 'test-key', base_url: base_url) }
  let(:cl_sid)      { "CL#{'2' * 32}" }
  let(:cr_sid)      { "CR#{'3' * 32}" }
  let(:pg_sid)      { "PG#{'7' * 32}" }
  let(:json)        { { 'Content-Type' => 'application/json' } }

  def fixture
    @fixture ||= JSON.parse(File.read(File.join(__dir__, 'fixtures/voiceml-openapi.json')))
  end

  def canonical_path
    '/2010-04-01/Accounts/{AccountSid}/SIP/CredentialLists/{CredentialListSid}/' \
      'Credentials/{Sid}/ProvisionCodes/{ProvisionCodeSid}.json'
  end

  def provision_code_path
    "/2010-04-01/Accounts/#{account_sid}/SIP/CredentialLists/#{cl_sid}/" \
      "Credentials/#{cr_sid}/ProvisionCodes/#{pg_sid}.json"
  end

  it 'declares the canonical revocation operation, path parameters, and responses' do
    item = fixture.dig('paths', canonical_path)
    operation = item.fetch('delete')

    expect(fixture['paths'].length).to eq(202)
    expect(operation['operationId']).to eq('sip_credentials.provision_codes.delete')
    expect(operation).not_to have_key('requestBody')
    expect(operation['responses'].keys).to eq(%w[204 401 404 429 500 503])
    expect(operation.dig('responses', '204')).to eq('description' => 'Provisioning activation code revoked.')
    expect(item['parameters']).to eq(
      [
        { '$ref' => '#/components/parameters/AccountSid' },
        { '$ref' => '#/components/parameters/SipParentCredentialListSid' },
        { '$ref' => '#/components/parameters/SipCredentialSid' },
        { '$ref' => '#/components/parameters/SipProvisionCodeSid' }
      ]
    )
    parameter = fixture.dig('components', 'parameters', 'SipProvisionCodeSid')
    expect(parameter.values_at('in', 'name', 'required')).to eq(['path', 'ProvisionCodeSid', true])
    expect(parameter.dig('schema', 'pattern')).to eq('^PG[0-9a-f]{32}$')
  end

  it 'DELETEs the scoped provision code without a body and returns nil on 204' do
    request = stub_request(:delete, "#{base_url}#{provision_code_path}")
              .with do |req|
                req.body.to_s.empty? && !req.headers.key?('Content-Type') &&
                  !req.headers.key?('Idempotency-Key')
              end
              .to_return(status: 204, body: '')

    result = client.with_idempotency_key('revoke-1') do |scoped|
      scoped.sip.credential_lists.delete_provision_code(cl_sid, cr_sid, pg_sid)
    end

    expect(result).to be_nil
    expect(request).to have_been_requested.once
  end

  it 'decodes an unknown or already-revoked provision code as NotFoundError' do
    error_body = {
      code: 20_404,
      message: 'The requested provisioning code was not found',
      more_info: 'https://www.twilio.com/docs/errors/20404',
      status: 404
    }
    request = stub_request(:delete, "#{base_url}#{provision_code_path}")
              .to_return(status: 404, body: error_body.to_json, headers: json)

    expect { client.sip.credential_lists.delete_provision_code(cl_sid, cr_sid, pg_sid) }
      .to raise_error(VoiceML::NotFoundError) do |error|
        expect(error.status_code).to eq(404)
        expect(error.code).to eq(20_404)
        expect(error.body).to eq(error_body.transform_keys(&:to_s))
      end
    expect(request).to have_been_requested.once
  end
end
