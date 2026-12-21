# frozen_string_literal: true

require_relative 'base'

require_relative '../models/voice_v1'
require_relative '../models/exports'

module VoiceML
  # `client.voice_v1` — Twilio Voice v1 (voice.twilio.com/v1) surface.
  # Sits outside the /2010-04-01/Accounts/... namespace; account resolved from Basic auth.
  class VoiceV1Resource
    attr_reader :ip_records, :source_ip_mappings, :byoc_trunks,
                :connection_policies, :dialing_permissions, :archived_calls, :export_days

    def initialize(transport)
      @ip_records          = VoiceV1IpRecordsResource.new(transport)
      @source_ip_mappings  = VoiceV1SourceIpMappingsResource.new(transport)
      @byoc_trunks         = VoiceV1ByocTrunksResource.new(transport)
      @connection_policies = VoiceV1ConnectionPoliciesResource.new(transport)
      @dialing_permissions = VoiceV1DialingPermissionsResource.new(transport)
      @archived_calls      = VoiceV1ArchivedCallsResource.new(transport)
      @export_days         = VoiceV1ExportDaysResource.new(transport)
    end
  end

  # /v1/Archives/{Date}/Calls/{Sid} — archived calls in Bulk Export.
  class VoiceV1ArchivedCallsResource
    include FieldMapping

    def initialize(transport)
      @transport = transport
    end

    # Delete one archived call record without deleting the live Voice API call.
    # Unknown calls and repeated deletion are idempotent 204 responses.
    #
    # @return [nil]
    def delete(date, sid)
      @transport.request(:delete, segment_path('/v1/Archives', date, 'Calls', sid))
      nil
    end
  end

  # /v1/Exports/Calls/Days and /v1/Exports/Calls/Days/{Day} — Calls Day
  # JSON-lines files in Bulk Export.
  class VoiceV1ExportDaysResource
    include V1Pages
    include FieldMapping

    def initialize(transport)
      @transport = transport
    end

    # @return [VoiceML::VoiceV1ExportDayList]
    def list
      VoiceV1ExportDayList.new(@transport.request(:get, '/v1/Exports/Calls/Days'))
    end

    # Fetch a Calls Day file, following the presigned redirect without sending
    # credentials to another origin.
    #
    # @return [VoiceML::ExportDownload]
    def fetch(day)
      status, content, headers = @transport.fetch_bytes(
        segment_path('/v1/Exports', 'Calls', 'Days', day)
      )
      content_type = headers['content-type']
      content_type = content_type.first if content_type.is_a?(Array)
      x_amz_id = headers['x-amz-id-2']
      ExportDownload.new(
        date: day,
        content: content,
        content_type: content_type || 'application/octet-stream',
        via_redirect: status == 200 && !x_amz_id.nil?
      )
    end
  end

  # /v1/IpRecords + /v1/IpRecords/{Sid}
  class VoiceV1IpRecordsResource
    include V1Pages
    include FieldMapping

    def initialize(transport)
      @transport = transport
    end

    def list(page_size: nil, page: nil, page_token: nil)
      params = {}
      params['PageSize'] = page_size unless page_size.nil?
      params['Page'] = page unless page.nil?
      params['PageToken'] = page_token unless page_token.nil?
      VoiceV1IpRecordList.new(@transport.request(:get, '/v1/IpRecords', params: params))
    end

    def create(ip_address:, friendly_name: nil, cidr_prefix_length: nil)
      form = { 'IpAddress' => ip_address }
      form['FriendlyName']     = friendly_name unless friendly_name.nil?
      form['CidrPrefixLength'] = cidr_prefix_length unless cidr_prefix_length.nil?
      VoiceV1IpRecord.from_hash(@transport.request(:post, '/v1/IpRecords', form: form))
    end

    def fetch(sid)
      VoiceV1IpRecord.from_hash(@transport.request(:get, "/v1/IpRecords/#{encode_path_segment(sid)}"))
    end

    def update(sid, friendly_name: nil)
      form = {}
      form['FriendlyName'] = friendly_name unless friendly_name.nil?
      VoiceV1IpRecord.from_hash(@transport.request(:post, "/v1/IpRecords/#{encode_path_segment(sid)}", form: form))
    end

    def delete(sid)
      @transport.request(:delete, "/v1/IpRecords/#{encode_path_segment(sid)}")
      nil
    end
  end

  # /v1/SourceIpMappings + /v1/SourceIpMappings/{Sid}
  class VoiceV1SourceIpMappingsResource
    include V1Pages
    include FieldMapping

    def initialize(transport)
      @transport = transport
    end

    def list(page_size: nil, page: nil, page_token: nil)
      params = {}
      params['PageSize'] = page_size unless page_size.nil?
      params['Page'] = page unless page.nil?
      params['PageToken'] = page_token unless page_token.nil?
      VoiceV1SourceIpMappingList.new(@transport.request(:get, '/v1/SourceIpMappings', params: params))
    end

    def create(ip_record_sid:, sip_domain_sid:)
      form = { 'IpRecordSid' => ip_record_sid, 'SipDomainSid' => sip_domain_sid }
      VoiceV1SourceIpMapping.from_hash(@transport.request(:post, '/v1/SourceIpMappings', form: form))
    end

    def fetch(sid)
      VoiceV1SourceIpMapping.from_hash(@transport.request(:get, "/v1/SourceIpMappings/#{encode_path_segment(sid)}"))
    end

    def update(sid, sip_domain_sid:)
      form = { 'SipDomainSid' => sip_domain_sid }
      VoiceV1SourceIpMapping.from_hash(@transport.request(:post, "/v1/SourceIpMappings/#{encode_path_segment(sid)}",
                                                          form: form))
    end

    def delete(sid)
      @transport.request(:delete, "/v1/SourceIpMappings/#{encode_path_segment(sid)}")
      nil
    end
  end

  # /v1/ByocTrunks + /v1/ByocTrunks/{Sid}
  class VoiceV1ByocTrunksResource
    include V1Pages
    include FieldMapping

    TRUNK_FIELDS = {
      'FriendlyName' => :friendly_name,
      'VoiceUrl' => :voice_url,
      'VoiceMethod' => :voice_method,
      'VoiceFallbackUrl' => :voice_fallback_url,
      'VoiceFallbackMethod' => :voice_fallback_method,
      'StatusCallbackUrl' => :status_callback_url,
      'StatusCallbackMethod' => :status_callback_method,
      'CnamLookupEnabled' => :cnam_lookup_enabled,
      'ConnectionPolicySid' => :connection_policy_sid,
      'FromDomainSid' => :from_domain_sid
    }.freeze

    def initialize(transport)
      @transport = transport
    end

    def list(page_size: nil, page: nil, page_token: nil)
      params = {}
      params['PageSize'] = page_size unless page_size.nil?
      params['Page'] = page unless page.nil?
      params['PageToken'] = page_token unless page_token.nil?
      VoiceV1ByocTrunkList.new(@transport.request(:get, '/v1/ByocTrunks', params: params))
    end

    def create(**kwargs)
      VoiceV1ByocTrunk.from_hash(@transport.request(:post, '/v1/ByocTrunks', form: form_params(TRUNK_FIELDS, kwargs)))
    end

    def fetch(sid)
      VoiceV1ByocTrunk.from_hash(@transport.request(:get, "/v1/ByocTrunks/#{encode_path_segment(sid)}"))
    end

    def update(sid, **kwargs)
      VoiceV1ByocTrunk.from_hash(@transport.request(:post, "/v1/ByocTrunks/#{encode_path_segment(sid)}",
                                                    form: form_params(TRUNK_FIELDS, kwargs)))
    end

    def delete(sid)
      @transport.request(:delete, "/v1/ByocTrunks/#{encode_path_segment(sid)}")
      nil
    end
  end

  # /v1/ConnectionPolicies + /v1/ConnectionPolicies/{Sid} + nested /Targets
  class VoiceV1ConnectionPoliciesResource
    include V1Pages
    include FieldMapping

    TARGET_FIELDS = {
      'Target' => :target,
      'FriendlyName' => :friendly_name,
      'Priority' => :priority,
      'Weight' => :weight,
      'Enabled' => :enabled
    }.freeze

    def initialize(transport)
      @transport = transport
    end

    def list(page_size: nil, page: nil, page_token: nil)
      params = {}
      params['PageSize'] = page_size unless page_size.nil?
      params['Page'] = page unless page.nil?
      params['PageToken'] = page_token unless page_token.nil?
      VoiceV1ConnectionPolicyList.new(@transport.request(:get, '/v1/ConnectionPolicies', params: params))
    end

    def create(friendly_name: nil)
      form = {}
      form['FriendlyName'] = friendly_name unless friendly_name.nil?
      VoiceV1ConnectionPolicy.from_hash(@transport.request(:post, '/v1/ConnectionPolicies', form: form))
    end

    def fetch(sid)
      VoiceV1ConnectionPolicy.from_hash(@transport.request(:get, "/v1/ConnectionPolicies/#{encode_path_segment(sid)}"))
    end

    def update(sid, friendly_name: nil)
      form = {}
      form['FriendlyName'] = friendly_name unless friendly_name.nil?
      VoiceV1ConnectionPolicy.from_hash(@transport.request(:post, "/v1/ConnectionPolicies/#{encode_path_segment(sid)}",
                                                           form: form))
    end

    def delete(sid)
      @transport.request(:delete, "/v1/ConnectionPolicies/#{encode_path_segment(sid)}")
      nil
    end

    # --- /v1/ConnectionPolicies/{ConnectionPolicySid}/Targets ---
    def list_targets(connection_policy_sid, page_size: nil, page: nil, page_token: nil)
      params = {}
      params['PageSize'] = page_size unless page_size.nil?
      params['Page'] = page unless page.nil?
      params['PageToken'] = page_token unless page_token.nil?
      VoiceV1ConnectionPolicyTargetList.new(
        @transport.request(:get, "/v1/ConnectionPolicies/#{encode_path_segment(connection_policy_sid)}/Targets",
                           params: params)
      )
    end

    def create_target(connection_policy_sid, target:, friendly_name: nil, priority: nil, weight: nil, enabled: nil)
      kwargs = { target: target, friendly_name: friendly_name, priority: priority, weight: weight, enabled: enabled }
      VoiceV1ConnectionPolicyTarget.from_hash(
        @transport.request(:post, "/v1/ConnectionPolicies/#{encode_path_segment(connection_policy_sid)}/Targets",
                           form: build_target_form(kwargs))
      )
    end

    def fetch_target(connection_policy_sid, sid)
      VoiceV1ConnectionPolicyTarget.from_hash(
        @transport.request(:get,
                           segment_path('/v1/ConnectionPolicies', connection_policy_sid, 'Targets', sid))
      )
    end

    def update_target(connection_policy_sid, sid, **kwargs)
      VoiceV1ConnectionPolicyTarget.from_hash(
        @transport.request(:post, segment_path('/v1/ConnectionPolicies', connection_policy_sid, 'Targets', sid),
                           form: build_target_form(kwargs))
      )
    end

    def delete_target(connection_policy_sid, sid)
      @transport.request(:delete,
                         segment_path('/v1/ConnectionPolicies', connection_policy_sid, 'Targets', sid))
      nil
    end

    private

    def build_target_form(kwargs)
      form_params(TARGET_FIELDS, kwargs)
    end
  end

  # /v1/Settings and /v1/DialingPermissions.
  class VoiceV1DialingPermissionsResource
    include V1Pages
    include FieldMapping

    COUNTRY_LIST_FIELDS = {
      'IsoCode' => :iso_code,
      'Continent' => :continent,
      'CountryCode' => :country_code,
      'LowRiskNumbersEnabled' => :low_risk_numbers_enabled,
      'HighRiskSpecialNumbersEnabled' => :high_risk_special_numbers_enabled,
      'HighRiskTollfraudNumbersEnabled' => :high_risk_tollfraud_numbers_enabled,
      'PageSize' => :page_size,
      'Page' => :page,
      'PageToken' => :page_token
    }.freeze

    PREFIX_LIST_FIELDS = {
      'PageSize' => :page_size,
      'Page' => :page,
      'PageToken' => :page_token
    }.freeze

    def initialize(transport)
      @transport = transport
    end

    def fetch_settings
      VoiceV1DialingPermissionsSettings.from_hash(@transport.request(:get, '/v1/Settings'))
    end

    def update_settings(dialing_permissions_inheritance: nil)
      form = {}
      unless dialing_permissions_inheritance.nil?
        form['DialingPermissionsInheritance'] =
          dialing_permissions_inheritance
      end
      VoiceV1DialingPermissionsSettings.from_hash(@transport.request(:post, '/v1/Settings', form: form))
    end

    # @return [VoiceML::VoiceV1DialingPermissionsCountryBulkUpdate]
    def create_bulk_country_update(update_request:)
      VoiceV1DialingPermissionsCountryBulkUpdate.from_hash(
        @transport.request(:post, '/v1/DialingPermissions/BulkCountryUpdates',
                           form: { 'UpdateRequest' => update_request })
      )
    end

    # @return [VoiceML::VoiceV1DialingPermissionsCountryList]
    def list_countries(**kwargs)
      VoiceV1DialingPermissionsCountryList.from_hash(
        @transport.request(:get, '/v1/DialingPermissions/Countries',
                           params: form_params(COUNTRY_LIST_FIELDS, kwargs))
      )
    end

    # @return [VoiceML::VoiceV1DialingPermissionsCountry]
    def fetch_country(iso_code)
      VoiceV1DialingPermissionsCountry.from_hash(
        @transport.request(:get, "/v1/DialingPermissions/Countries/#{encode_path_segment(iso_code)}")
      )
    end

    # @return [VoiceML::VoiceV1DialingPermissionsHrsPrefixList]
    def list_high_risk_special_prefixes(iso_code, **kwargs)
      VoiceV1DialingPermissionsHrsPrefixList.from_hash(
        @transport.request(:get,
                           "/v1/DialingPermissions/Countries/#{encode_path_segment(iso_code)}/HighRiskSpecialPrefixes",
                           params: form_params(PREFIX_LIST_FIELDS, kwargs))
      )
    end
  end
end
