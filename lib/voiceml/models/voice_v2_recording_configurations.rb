# frozen_string_literal: true

require_relative 'common'

module VoiceML
  # Status callback block inside a Voice v2 Recording Configuration.
  class VoiceV2RecordingStatusCallback
    include RawAttributes

    ATTRIBUTES = %w[events method url].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", raw_value(attrs, f)) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Composition policy (channels, track, trim) of a Recording Configuration.
  class VoiceV2RecordingCompositionPolicy
    include RawAttributes

    ATTRIBUTES = %w[channels track trim].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", raw_value(attrs, f)) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One features entry of a Voice v2 Recording Configuration.
  class VoiceV2RecordingFeature
    include RawAttributes

    attr_reader :description, :feature_id, :type

    def initialize(attrs = {})
      @raw_attributes = attrs
      @description = raw_value(attrs, 'description')
      @feature_id = raw_value(attrs, 'featureId')
      @type = raw_value(attrs, 'type')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One mediaTransformations entry of a Voice v2 Recording Configuration.
  class VoiceV2RecordingMediaTransformation
    include RawAttributes

    attr_reader :description, :media_transformation_id, :type

    def initialize(attrs = {})
      @raw_attributes = attrs
      @description = raw_value(attrs, 'description')
      @media_transformation_id = raw_value(attrs, 'mediaTransformationId')
      @type = raw_value(attrs, 'type')
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Configuration object inside a Voice v2 Recording Configuration (camelCase wire keys).
  class VoiceV2RecordingConfigurationObject
    include RawAttributes

    attr_reader :configuration_type, :composition_policy, :call_recording_status_callback,
                :conference_recording_status_callback, :features, :media_transformations

    def initialize(attrs = {})
      @raw_attributes = attrs
      @configuration_type = raw_value(attrs, 'configurationType')
      @composition_policy = VoiceV2RecordingCompositionPolicy.from_hash(raw_value(attrs, 'compositionPolicy'))
      cb = raw_value(attrs, 'callRecordingStatusCallback')
      @call_recording_status_callback = VoiceV2RecordingStatusCallback.from_hash(cb)
      conf_cb = raw_value(attrs, 'conferenceRecordingStatusCallback')
      @conference_recording_status_callback = VoiceV2RecordingStatusCallback.from_hash(conf_cb)
      feats = raw_value(attrs, 'features')
      @features = feats&.map { |f| VoiceV2RecordingFeature.from_hash(f) }
      mts = raw_value(attrs, 'mediaTransformations')
      @media_transformations = mts&.map { |m| VoiceV2RecordingMediaTransformation.from_hash(m) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # Meta envelope (direct_token, list_key, next_token, page_size, previous_token) of a list page.
  class VoiceV2RecordingConfigurationListMeta
    include RawAttributes

    ATTRIBUTES = %w[direct_token list_key next_token page_size previous_token].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", raw_value(attrs, f)) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # A Voice v2 Recording Configuration resource.
  class VoiceV2RecordingConfiguration
    include RawAttributes

    ATTRIBUTES = %w[account_sid date_created date_updated description id unique_name].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym), :configuration)

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", raw_value(attrs, f)) }
      @configuration = VoiceV2RecordingConfigurationObject.from_hash(raw_value(attrs, 'configuration'))
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One {content, meta} page of Voice v2 Recording Configurations.
  class VoiceV2RecordingConfigurationList
    include RawAttributes

    attr_reader :content, :meta

    def initialize(attrs = {})
      @raw_attributes = attrs
      @content = (raw_value(attrs, 'content') || []).map { |item| VoiceV2RecordingConfiguration.from_hash(item) }
      @meta = VoiceV2RecordingConfigurationListMeta.from_hash(raw_value(attrs, 'meta'))
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end
end
