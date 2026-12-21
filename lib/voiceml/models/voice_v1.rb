# frozen_string_literal: true

require_relative 'common'

module VoiceML
  # Twilio Voice v1 (voice.twilio.com/v1) resources.
  #
  # Distinct from the 2010-04-01 surface in two ways:
  #   - No `/Accounts/{AccountSid}` segment — account resolves from HTTP Basic auth.
  #   - List pages carry a `meta` envelope (URLs + page/page_size + key) instead of
  #     the flat Twilio2010 `next_page_uri` shape.
  #
  # Includes BYOC trunks, connection policies and targets, source-IP mappings,
  # IP records, DialingPermissions settings, countries, high-risk prefixes and
  # bulk country updates.

  # VoiceV1IpRecord — `IL...`.
  class VoiceV1IpRecord
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid sid friendly_name ip_address cidr_prefix_length
      date_created date_updated url
    ].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Voice v1 IP record resources, with its `meta` paging fields.
  class VoiceV1IpRecordList
    include RawAttributes
    include V1Pageable

    attr_reader :ip_records

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @ip_records = (hash['ip_records'] || []).map { |h| VoiceV1IpRecord.from_hash(h) }
    end
  end

  # VoiceV1SourceIpMapping — `IB...`. Binds an IpRecord to a SipDomain.
  class VoiceV1SourceIpMapping
    include RawAttributes

    ATTRIBUTES = %w[
      sid ip_record_sid sip_domain_sid date_created date_updated url
    ].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Voice v1 source IP mapping resources, with its `meta` paging fields.
  class VoiceV1SourceIpMappingList
    include RawAttributes
    include V1Pageable

    attr_reader :source_ip_mappings

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @source_ip_mappings = (hash['source_ip_mappings'] || []).map { |h| VoiceV1SourceIpMapping.from_hash(h) }
    end
  end

  # VoiceV1ByocTrunk — `BY...`. Bring-your-own-carrier trunk.
  class VoiceV1ByocTrunk
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid sid friendly_name voice_url voice_method voice_fallback_url
      voice_fallback_method status_callback_url status_callback_method
      cnam_lookup_enabled connection_policy_sid from_domain_sid
      date_created date_updated url
    ].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Voice v1 BYOC trunk resources, with its `meta` paging fields.
  class VoiceV1ByocTrunkList
    include RawAttributes
    include V1Pageable

    attr_reader :byoc_trunks

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @byoc_trunks = (hash['byoc_trunks'] || []).map { |h| VoiceV1ByocTrunk.from_hash(h) }
    end
  end

  # VoiceV1ConnectionPolicy — `NY...`.
  class VoiceV1ConnectionPolicy
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid sid friendly_name date_created date_updated url links
    ].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Voice v1 connection policy resources, with its `meta` paging fields.
  class VoiceV1ConnectionPolicyList
    include RawAttributes
    include V1Pageable

    attr_reader :connection_policies

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @connection_policies = (hash['connection_policies'] || []).map { |h| VoiceV1ConnectionPolicy.from_hash(h) }
    end
  end

  # VoiceV1ConnectionPolicyTarget — `NE...`. Scoped to a parent ConnectionPolicy.
  class VoiceV1ConnectionPolicyTarget
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid connection_policy_sid sid friendly_name target priority weight
      enabled date_created date_updated url
    ].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Voice v1 connection policy target resources, with its `meta` paging fields.
  class VoiceV1ConnectionPolicyTargetList
    include RawAttributes
    include V1Pageable

    attr_reader :targets

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @targets = (hash['targets'] || []).map { |h| VoiceV1ConnectionPolicyTarget.from_hash(h) }
    end
  end

  # VoiceV1ExportDay — one Calls Day object in Bulk Export.
  class VoiceV1ExportDay
    include RawAttributes

    ATTRIBUTES = %w[
      create_date day friendly_name redirect_to resource_type size
    ].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Calls Day export resources, with its `meta` paging fields.
  class VoiceV1ExportDayList
    include RawAttributes
    include V1Pageable

    attr_reader :days

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @days = (hash['days'] || []).map { |h| VoiceV1ExportDay.from_hash(h) }
    end

    def self.from_hash(hash) = new(hash || {})
  end

  # VoiceV1DialingPermissionsSettings — `/v1/Settings`.
  class VoiceV1DialingPermissionsSettings
    include RawAttributes

    ATTRIBUTES = %w[dialing_permissions_inheritance url].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Result of a bulk dialing-permission country update.
  class VoiceV1DialingPermissionsCountryBulkUpdate
    include RawAttributes

    ATTRIBUTES = %w[update_count update_request].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # A country's dialing-permission settings.
  class VoiceV1DialingPermissionsCountry
    include RawAttributes

    ATTRIBUTES = %w[
      continent country_codes high_risk_special_numbers_enabled
      high_risk_tollfraud_numbers_enabled iso_code links
      low_risk_numbers_enabled name url
    ].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Voice v1 dialing permissions country resources, with its `meta` paging fields.
  class VoiceV1DialingPermissionsCountryList
    include RawAttributes
    include V1Pageable

    attr_reader :content

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @content = (hash['content'] || []).map { |h| VoiceV1DialingPermissionsCountry.from_hash(h) }
    end

    def self.from_hash(hash) = new(hash || {})
  end

  # One high-risk special prefix for a country.
  class VoiceV1DialingPermissionsHrsPrefix
    include RawAttributes

    ATTRIBUTES = %w[prefix].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Voice v1 dialing permissions high-risk special prefix resources, with its `meta` paging fields.
  class VoiceV1DialingPermissionsHrsPrefixList
    include RawAttributes
    include V1Pageable

    attr_reader :content

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @content = (hash['content'] || []).map { |h| VoiceV1DialingPermissionsHrsPrefix.from_hash(h) }
    end

    def self.from_hash(hash) = new(hash || {})
  end
end
