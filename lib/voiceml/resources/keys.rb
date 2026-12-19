# frozen_string_literal: true

require_relative 'base'
require_relative '../models/keys'

module VoiceML
  # Operations on the account's API signing Keys.
  class KeysResource < BaseResource
    LIST_FIELDS = {
      'Page' => :page,
      'PageSize' => :page_size,
      'PageToken' => :page_token
    }.freeze

    # @return [VoiceML::KeyList]
    def list(**kwargs)
      KeyList.from_hash(
        @transport.request(:get, path('Keys'), params: form_params(LIST_FIELDS, kwargs))
      )
    end

    # Create a signing Key. Its secret is returned only by this operation.
    # @return [VoiceML::NewKey]
    def create(friendly_name: nil)
      form = friendly_name.nil? ? {} : { 'FriendlyName' => friendly_name }
      NewKey.from_hash(@transport.request(:post, path('Keys'), form: form))
    end

    # @return [VoiceML::Key]
    def fetch(sid)
      Key.from_hash(@transport.request(:get, path('Keys', sid)))
    end

    # @return [VoiceML::Key]
    def update(sid, friendly_name: nil)
      form = friendly_name.nil? ? {} : { 'FriendlyName' => friendly_name }
      Key.from_hash(@transport.request(:post, path('Keys', sid), form: form))
    end

    # @return [nil]
    def delete(sid)
      @transport.request(:delete, path('Keys', sid))
      nil
    end
  end
end
