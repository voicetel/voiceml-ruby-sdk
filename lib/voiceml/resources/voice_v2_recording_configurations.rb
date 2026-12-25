# frozen_string_literal: true

require_relative 'base'
require_relative '../models/voice_v2_recording_configurations'

module VoiceML
  # `client.voice_v2_recording_configurations` — Voice v2 Recording Configurations
  # CRUD at `/v2/Configurations/Recording` on the default host. JSON request bodies
  # (no `.json` suffix); updates and deletes by unique name are refused by the API.
  class VoiceV2RecordingConfigurationsResource
    include FieldMapping

    ROOT = '/v2/Configurations/Recording'
    FIELDS = %i[configuration description unique_name].freeze
    private_constant :ROOT, :FIELDS

    def initialize(transport)
      @transport = transport
    end

    # @param kwargs [Hash] `configuration:` (required hash), optional `description:` and `unique_name:`
    def create(**kwargs)
      VoiceV2RecordingConfiguration.from_hash(
        @transport.request(:post, ROOT, json: json_params(FIELDS, kwargs))
      )
    end

    # Fetch by configuration id or unique_name.
    def fetch(id_or_unique_name)
      VoiceV2RecordingConfiguration.from_hash(
        @transport.request(:get, "#{ROOT}/#{encode_path_segment(id_or_unique_name)}")
      )
    end

    # List oldest first (`page_size:` 1..1000, `page_token:` opaque token).
    def list(page_size: nil, page_token: nil)
      params = {}
      params['pageSize'] = page_size unless page_size.nil?
      params['pageToken'] = page_token unless page_token.nil?
      VoiceV2RecordingConfigurationList.from_hash(
        @transport.request(:get, ROOT, params: params)
      )
    end

    # Full-replace by configuration id.
    def update(id_or_unique_name, **kwargs)
      VoiceV2RecordingConfiguration.from_hash(
        @transport.request(:put, "#{ROOT}/#{encode_path_segment(id_or_unique_name)}",
                           json: json_params(FIELDS, kwargs))
      )
    end

    # Delete by configuration id; returns nil after the 204 response.
    def delete(id_or_unique_name)
      @transport.request(:delete, "#{ROOT}/#{encode_path_segment(id_or_unique_name)}")
      nil
    end
  end
end
