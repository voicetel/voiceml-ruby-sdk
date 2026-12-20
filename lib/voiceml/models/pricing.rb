# frozen_string_literal: true

require_relative 'common'
require_relative 'voice_v1' # V1Pageable lives here; PricingCountriesList reuses the `meta` envelope

module VoiceML
  # Twilio Pricing (pricing.twilio.com) v1/v2 response models.
  #
  # VoiceML has no dedicated pricing subdomain, so these ride the default host
  # (`voiceml.voicetel.com`) under `/v1` and `/v2`. All operations are read-only GETs.
  # Every field is permissive/nullable — VoiceML is NANP-only, so a `Countries` list
  # carries exactly one entry and a `Numbers` fetch 404s for non-NANP destinations.

  # --- Price leaves ---------------------------------------------------------

  # Pricing inbound call price model.
  class PricingInboundCallPrice
    include RawAttributes

    ATTRIBUTES = %w[base_price current_price number_type].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing outbound call price model.
  class PricingOutboundCallPrice
    include RawAttributes

    ATTRIBUTES = %w[base_price current_price].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing outbound call price with origin model.
  class PricingOutboundCallPriceWithOrigin
    include RawAttributes

    attr_reader :origination_prefixes, :base_price, :current_price

    def initialize(attrs = {})
      @raw_attributes = attrs
      @origination_prefixes = raw_value(attrs, 'origination_prefixes') || []
      @base_price    = raw_value(attrs, 'base_price')
      @current_price = raw_value(attrs, 'current_price')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing outbound prefix price model.
  class PricingOutboundPrefixPrice
    include RawAttributes

    attr_reader :prefixes, :base_price, :current_price, :friendly_name

    def initialize(attrs = {})
      @raw_attributes = attrs
      @prefixes      = raw_value(attrs, 'prefixes') || []
      @base_price    = raw_value(attrs, 'base_price')
      @current_price = raw_value(attrs, 'current_price')
      @friendly_name = raw_value(attrs, 'friendly_name')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing outbound prefix price with origin model.
  class PricingOutboundPrefixPriceWithOrigin
    include RawAttributes

    attr_reader :origination_prefixes, :destination_prefixes, :base_price, :current_price, :friendly_name

    def initialize(attrs = {})
      @raw_attributes = attrs
      @origination_prefixes = raw_value(attrs, 'origination_prefixes') || []
      @destination_prefixes = raw_value(attrs, 'destination_prefixes') || []
      @base_price    = raw_value(attrs, 'base_price')
      @current_price = raw_value(attrs, 'current_price')
      @friendly_name = raw_value(attrs, 'friendly_name')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing outbound SMS price model.
  class PricingOutboundSMSPrice
    include RawAttributes

    attr_reader :carrier, :mcc, :mnc, :prices

    def initialize(attrs = {})
      @raw_attributes = attrs
      @carrier = raw_value(attrs, 'carrier')
      @mcc     = raw_value(attrs, 'mcc')
      @mnc     = raw_value(attrs, 'mnc')
      @prices  = raw_list(attrs, 'prices', PricingInboundCallPrice)
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing phone number price model.
  class PricingPhoneNumberPrice
    include RawAttributes

    ATTRIBUTES = %w[number_type base_price current_price].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # --- Countries list envelope ----------------------------------------------

  # Pricing country reference (name, ISO code and URL) model.
  class PricingCountryRef
    include RawAttributes

    ATTRIBUTES = %w[country iso_country url].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Pricing country summaries, with its `meta` paging fields.
  class PricingCountriesList
    include RawAttributes
    include V1Pageable

    attr_reader :countries

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @countries = (hash['countries'] || []).map { |h| PricingCountryRef.from_hash(h) }
    end
  end

  # --- Pricing v1 country / number bodies -----------------------------------

  # Pricing voice country model.
  class PricingVoiceCountry
    include RawAttributes

    attr_reader :country, :iso_country, :outbound_prefix_prices, :inbound_call_prices, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      @outbound_prefix_prices =
        raw_list(attrs, 'outbound_prefix_prices', PricingOutboundPrefixPrice)
      @inbound_call_prices =
        raw_list(attrs, 'inbound_call_prices', PricingInboundCallPrice)
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing voice number model.
  class PricingVoiceNumber
    include RawAttributes

    attr_reader :number, :country, :iso_country, :outbound_call_price, :inbound_call_price, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @number      = raw_value(attrs, 'number')
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      @outbound_call_price = PricingOutboundCallPrice.from_hash(attrs['outbound_call_price'])
      @inbound_call_price  = PricingInboundCallPrice.from_hash(attrs['inbound_call_price'])
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing messaging country model.
  class PricingMessagingCountry
    include RawAttributes

    attr_reader :country, :iso_country, :outbound_sms_prices, :inbound_sms_prices, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      @outbound_sms_prices =
        raw_list(attrs, 'outbound_sms_prices', PricingOutboundSMSPrice)
      @inbound_sms_prices =
        raw_list(attrs, 'inbound_sms_prices', PricingInboundCallPrice)
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Every field is nullable: an IsoCountry with no pricing data answers 200
  # with an all-null body, so `phone_number_prices` is `nil` (not `[]`) then.
  class PricingPhoneNumberCountry
    include RawAttributes

    attr_reader :country, :iso_country, :phone_number_prices, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      prices = raw_value(attrs, 'phone_number_prices')
      @phone_number_prices = prices&.map { |h| PricingPhoneNumberPrice.from_hash(h) }
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # --- Pricing v2 country / number bodies -----------------------------------

  # Pricing voice country v2 model.
  class PricingVoiceCountryV2
    include RawAttributes

    attr_reader :country, :iso_country, :outbound_prefix_prices, :inbound_call_prices, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      @outbound_prefix_prices =
        raw_list(attrs, 'outbound_prefix_prices', PricingOutboundPrefixPriceWithOrigin)
      @inbound_call_prices =
        raw_list(attrs, 'inbound_call_prices', PricingInboundCallPrice)
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing voice number v2 model.
  class PricingVoiceNumberV2
    include RawAttributes

    attr_reader :destination_number, :origination_number, :country, :iso_country,
                :outbound_call_prices, :inbound_call_price, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @destination_number = raw_value(attrs, 'destination_number')
      @origination_number = raw_value(attrs, 'origination_number')
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      @outbound_call_prices =
        raw_list(attrs, 'outbound_call_prices', PricingOutboundCallPriceWithOrigin)
      @inbound_call_price = PricingInboundCallPrice.from_hash(attrs['inbound_call_price'])
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing trunking country model.
  class PricingTrunkingCountry
    include RawAttributes

    attr_reader :country, :iso_country, :terminating_prefix_prices, :originating_call_prices, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      @terminating_prefix_prices =
        raw_list(attrs, 'terminating_prefix_prices', PricingOutboundPrefixPriceWithOrigin)
      @originating_call_prices =
        raw_list(attrs, 'originating_call_prices', PricingInboundCallPrice)
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Pricing trunking number model.
  class PricingTrunkingNumber
    include RawAttributes

    attr_reader :destination_number, :origination_number, :country, :iso_country,
                :terminating_prefix_prices, :originating_call_price, :price_unit, :url

    def initialize(attrs = {})
      @raw_attributes = attrs
      @destination_number = raw_value(attrs, 'destination_number')
      @origination_number = raw_value(attrs, 'origination_number')
      @country     = raw_value(attrs, 'country')
      @iso_country = raw_value(attrs, 'iso_country')
      @terminating_prefix_prices =
        raw_list(attrs, 'terminating_prefix_prices', PricingOutboundPrefixPriceWithOrigin)
      @originating_call_price = PricingInboundCallPrice.from_hash(attrs['originating_call_price'])
      @price_unit = raw_value(attrs, 'price_unit')
      @url        = raw_value(attrs, 'url')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end
end
