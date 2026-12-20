# frozen_string_literal: true

require_relative 'common'

module VoiceML
  # An API signing key. The secret is available only on NewKey, at creation.
  class Key
    include RawAttributes

    ATTRIBUTES = %w[sid friendly_name date_created date_updated].freeze

    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each do |field|
        value = attrs.key?(field) ? attrs[field] : attrs[field.to_sym]
        instance_variable_set("@#{field}", value)
      end
    end

    def self.from_hash(hash)
      return nil if hash.nil?

      new(hash)
    end
  end

  # A newly-created Key, including the secret returned only by create.
  class NewKey < Key
    attr_reader :secret

    def initialize(attrs = {})
      super
      @secret = attrs.key?('secret') ? attrs['secret'] : attrs[:secret]
    end

    # A redacted dump: never includes the one-time secret.
    def inspect
      "#<#{self.class.name} sid=#{@sid}>"
    end
    alias to_s inspect
  end

  # Paginated `GET /Keys` response.
  class KeyList
    include RawAttributes
    include Pageable

    attr_reader :keys

    def initialize(hash = {})
      @raw_attributes = hash
      assign_page_fields(hash)
      @keys = (hash['keys'] || []).map { |key| Key.from_hash(key) }
    end

    def self.from_hash(hash)
      new(hash || {})
    end
  end
end
