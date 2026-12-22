# frozen_string_literal: true

require_relative 'common'
require_relative 'voice_v1' # V1Pageable lives here; Conversations v1 reuses the same `meta` envelope

module VoiceML
  # Twilio Conversations v1 (conversations.twilio.com/v1) resources.
  #
  # Same /v1 conventions as Voice v1: Basic-auth account resolution, ISO-8601 dates,
  # `meta` list envelope (V1Pageable). 15 resources for v0.9.0:
  #   - Conversation (CH...), ConversationMessage (IM...), ConversationParticipant (MB...)
  #   - ConversationMessageReceipt (DY...), ConversationScopedWebhook (WH...)
  #   - Role (RL...), User (US...), Credential (CR...)
  #   - Configuration, ConfigurationWebhook, ConfigAddress (IG...)
  #   - ParticipantConversation, ConversationWithParticipants, UserConversation
  #   - Service (IS...) + ServiceConversation (CH..., service-scoped)

  # ConversationsV1Conversation — `CH...`.
  class ConversationsV1Conversation
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid messaging_service_sid sid friendly_name
      unique_name attributes state date_created date_updated timers url links bindings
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

  # One page of Conversations v1 conversation resources, with its `meta` paging fields.
  class ConversationsV1ConversationList
    include RawAttributes
    include V1Pageable

    attr_reader :conversations

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @conversations = (hash['conversations'] || []).map { |h| ConversationsV1Conversation.from_hash(h) }
    end
  end

  # ConversationsV1ConversationMessage — `IM...`.
  class ConversationsV1ConversationMessage
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid conversation_sid sid index author body media attributes
      participant_sid date_created date_updated url delivery links content_sid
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

  # One page of Conversations v1 conversation message resources, with its `meta` paging fields.
  class ConversationsV1ConversationMessageList
    include RawAttributes
    include V1Pageable

    attr_reader :messages

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @messages = (hash['messages'] || []).map { |h| ConversationsV1ConversationMessage.from_hash(h) }
    end
  end

  # Provider-specific channel metadata for a Conversation Message.
  class ConversationsV1ConversationMessageChannelMetadata
    include RawAttributes

    ATTRIBUTES = %w[conversation_sid data message_sid type url].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # ConversationsV1ConversationParticipant — `MB...`.
  class ConversationsV1ConversationParticipant
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid conversation_sid sid identity attributes messaging_binding
      role_sid date_created date_updated url last_read_message_index last_read_timestamp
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

  # One page of Conversations v1 conversation participant resources, with its `meta` paging fields.
  class ConversationsV1ConversationParticipantList
    include RawAttributes
    include V1Pageable

    attr_reader :participants

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @participants = (hash['participants'] || []).map { |h| ConversationsV1ConversationParticipant.from_hash(h) }
    end
  end

  # ConversationsV1ConversationMessageReceipt — `DY...`.
  class ConversationsV1ConversationMessageReceipt
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid conversation_sid sid message_sid channel_message_sid
      participant_sid status error_code date_created date_updated url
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

  # One page of Conversations v1 conversation message receipt resources, with its `meta` paging fields.
  class ConversationsV1ConversationMessageReceiptList
    include RawAttributes
    include V1Pageable

    attr_reader :delivery_receipts

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @delivery_receipts = (hash['delivery_receipts'] || []).map do |h|
        ConversationsV1ConversationMessageReceipt.from_hash(h)
      end
    end
  end

  # ConversationsV1ConversationScopedWebhook — `WH...`.
  class ConversationsV1ConversationScopedWebhook
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid conversation_sid target url configuration date_created date_updated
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

  # One page of Conversations v1 conversation scoped webhook resources, with its `meta` paging fields.
  class ConversationsV1ConversationScopedWebhookList
    include RawAttributes
    include V1Pageable

    attr_reader :webhooks

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @webhooks = (hash['webhooks'] || []).map { |h| ConversationsV1ConversationScopedWebhook.from_hash(h) }
    end
  end

  # ConversationsV1Role — `RL...`.
  class ConversationsV1Role
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid chat_service_sid friendly_name type permissions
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

  # One page of Conversations v1 role resources, with its `meta` paging fields.
  class ConversationsV1RoleList
    include RawAttributes
    include V1Pageable

    attr_reader :roles

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @roles = (hash['roles'] || []).map { |h| ConversationsV1Role.from_hash(h) }
    end
  end

  # ConversationsV1User — `US...`.
  class ConversationsV1User
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid chat_service_sid role_sid identity friendly_name attributes
      is_online is_notifiable date_created date_updated url links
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

  # One page of Conversations v1 user resources, with its `meta` paging fields.
  class ConversationsV1UserList
    include RawAttributes
    include V1Pageable

    attr_reader :users

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @users = (hash['users'] || []).map { |h| ConversationsV1User.from_hash(h) }
    end
  end

  # ConversationsV1Credential — `CR...` (push Credential — distinct from SipCredential).
  class ConversationsV1Credential
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid friendly_name type sandbox date_created date_updated url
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

  # One page of Conversations v1 credential resources, with its `meta` paging fields.
  class ConversationsV1CredentialList
    include RawAttributes
    include V1Pageable

    attr_reader :credentials

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @credentials = (hash['credentials'] || []).map { |h| ConversationsV1Credential.from_hash(h) }
    end
  end

  # ConversationsV1Configuration — account-level Conversations defaults.
  class ConversationsV1Configuration
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid default_chat_service_sid default_messaging_service_sid
      default_inactive_timer default_closed_timer url links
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

  # ConversationsV1ConfigurationWebhook — account-global webhook config.
  class ConversationsV1ConfigurationWebhook
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid method filters pre_webhook_url post_webhook_url target url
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

  # ConversationsV1ConfigAddress — `IG...`.
  class ConversationsV1ConfigAddress
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid type address friendly_name auto_creation
      date_created date_updated url address_country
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

  # One page of Conversations v1 config address resources, with its `meta` paging fields.
  class ConversationsV1ConfigAddressList
    include RawAttributes
    include V1Pageable

    attr_reader :address_configurations

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @address_configurations = (hash['address_configurations'] || []).map do |h|
        ConversationsV1ConfigAddress.from_hash(h)
      end
    end
  end

  # ConversationsV1ParticipantConversation — read-only join of Participant + Conversation.
  class ConversationsV1ParticipantConversation
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid participant_sid participant_user_sid
      participant_identity participant_messaging_binding conversation_sid
      conversation_unique_name conversation_friendly_name conversation_attributes
      conversation_date_created conversation_date_updated conversation_created_by
      conversation_state conversation_timers links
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

  # One page of Conversations v1 participant conversation resources, with its `meta` paging fields.
  class ConversationsV1ParticipantConversationList
    include RawAttributes
    include V1Pageable

    attr_reader :conversations

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @conversations = (hash['conversations'] || []).map { |h| ConversationsV1ParticipantConversation.from_hash(h) }
    end
  end

  # ConversationsV1ConversationWithParticipants — single-call conversation + initial participants.
  # Returned by POST /v1/ConversationWithParticipants; field-identical to ConversationsV1Conversation.
  class ConversationsV1ConversationWithParticipants
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid messaging_service_sid sid friendly_name
      unique_name attributes state date_created date_updated timers links bindings url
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

  # ConversationsV1UserConversation — a user's view of a conversation they belong to.
  class ConversationsV1UserConversation
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid conversation_sid unread_messages_count
      last_read_message_index participant_sid user_sid friendly_name conversation_state
      timers attributes date_created date_updated created_by notification_level
      unique_name url links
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

  # One page of Conversations v1 user conversation resources, with its `meta` paging fields.
  class ConversationsV1UserConversationList
    include RawAttributes
    include V1Pageable

    attr_reader :conversations

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @conversations = (hash['conversations'] || []).map { |h| ConversationsV1UserConversation.from_hash(h) }
    end
  end

  # ConversationsV1Service — `IS...`. Conversation service.
  class ConversationsV1Service
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid friendly_name date_created date_updated url links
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

  # One page of Conversations v1 service resources, with its `meta` paging fields.
  class ConversationsV1ServiceList
    include RawAttributes
    include V1Pageable

    attr_reader :services

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @services = (hash['services'] || []).map { |h| ConversationsV1Service.from_hash(h) }
    end
  end

  # ConversationsV1ServiceConversation — service-scoped Conversation; field-identical to
  # ConversationsV1Conversation. Twilio's service_conversation mirrors conversation.
  class ConversationsV1ServiceConversation
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid messaging_service_sid sid friendly_name
      unique_name attributes state date_created date_updated timers url links bindings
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

  # One page of Conversations v1 service conversation resources, with its `meta` paging fields.
  class ConversationsV1ServiceConversationList
    include RawAttributes
    include V1Pageable

    attr_reader :conversations

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @conversations = (hash['conversations'] || []).map { |h| ConversationsV1ServiceConversation.from_hash(h) }
    end
  end

  # ============================================================================
  # Phase 4 — service-scoped sub-resources under /v1/Services/{ChatServiceSid}/.
  # Field-shape mirrors the account-level equivalents; `chat_service_sid` is
  # included on every record.
  # ============================================================================

  # ConversationsV1ServiceConversationMessage — `IM...`, scoped to a Service.
  class ConversationsV1ServiceConversationMessage
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid conversation_sid sid index author body media
      attributes participant_sid date_created date_updated url delivery links content_sid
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

  # One page of Conversations v1 service conversation message resources, with its `meta` paging fields.
  class ConversationsV1ServiceConversationMessageList
    include RawAttributes
    include V1Pageable

    attr_reader :messages

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @messages = (hash['messages'] || []).map { |h| ConversationsV1ServiceConversationMessage.from_hash(h) }
    end
  end

  # ConversationsV1ServiceConversationParticipant — `MB...`, scoped to a Service.
  class ConversationsV1ServiceConversationParticipant
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid conversation_sid sid identity attributes
      messaging_binding role_sid date_created date_updated url
      last_read_message_index last_read_timestamp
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

  # One page of Conversations v1 service conversation participant resources, with its `meta` paging fields.
  class ConversationsV1ServiceConversationParticipantList
    include RawAttributes
    include V1Pageable

    attr_reader :participants

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @participants = (hash['participants'] || []).map do |h|
        ConversationsV1ServiceConversationParticipant.from_hash(h)
      end
    end
  end

  # ConversationsV1ServiceConversationMessageReceipt — `DY...`, scoped to a Service.
  class ConversationsV1ServiceConversationMessageReceipt
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid conversation_sid sid message_sid
      channel_message_sid participant_sid status error_code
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

  # One page of Conversations v1 service conversation message receipt resources, with its `meta` paging fields.
  class ConversationsV1ServiceConversationMessageReceiptList
    include RawAttributes
    include V1Pageable

    attr_reader :delivery_receipts

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @delivery_receipts = (hash['delivery_receipts'] || []).map do |h|
        ConversationsV1ServiceConversationMessageReceipt.from_hash(h)
      end
    end
  end

  # ConversationsV1ServiceConversationScopedWebhook — `WH...`, scoped to a Service.
  class ConversationsV1ServiceConversationScopedWebhook
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid chat_service_sid conversation_sid target url configuration
      date_created date_updated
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

  # One page of Conversations v1 service conversation scoped webhook resources, with its `meta` paging fields.
  class ConversationsV1ServiceConversationScopedWebhookList
    include RawAttributes
    include V1Pageable

    attr_reader :webhooks

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @webhooks = (hash['webhooks'] || []).map { |h| ConversationsV1ServiceConversationScopedWebhook.from_hash(h) }
    end
  end

  # ConversationsV1ServiceConversationWithParticipants — service-scoped
  # single-call conv + participants; field-identical to ServiceConversation.
  class ConversationsV1ServiceConversationWithParticipants
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid messaging_service_sid sid friendly_name
      unique_name attributes state date_created date_updated timers links bindings url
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

  # ConversationsV1ServiceParticipantConversation — read-only join, service-scoped.
  class ConversationsV1ServiceParticipantConversation
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid participant_sid participant_user_sid
      participant_identity participant_messaging_binding conversation_sid
      conversation_unique_name conversation_friendly_name conversation_attributes
      conversation_date_created conversation_date_updated conversation_created_by
      conversation_state conversation_timers links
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

  # One page of Conversations v1 service participant conversation resources, with its `meta` paging fields.
  class ConversationsV1ServiceParticipantConversationList
    include RawAttributes
    include V1Pageable

    attr_reader :conversations

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @conversations = (hash['conversations'] || []).map do |h|
        ConversationsV1ServiceParticipantConversation.from_hash(h)
      end
    end
  end

  # ConversationsV1ServiceUserConversation — a user's view of a service-scoped conversation.
  class ConversationsV1ServiceUserConversation
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid conversation_sid unread_messages_count
      last_read_message_index participant_sid user_sid friendly_name
      conversation_state timers attributes date_created date_updated created_by
      notification_level unique_name url links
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

  # One page of Conversations v1 service user conversation resources, with its `meta` paging fields.
  class ConversationsV1ServiceUserConversationList
    include RawAttributes
    include V1Pageable

    attr_reader :conversations

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @conversations = (hash['conversations'] || []).map { |h| ConversationsV1ServiceUserConversation.from_hash(h) }
    end
  end

  # ConversationsV1ServiceRole — `RL...`, scoped to a Service.
  class ConversationsV1ServiceRole
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid chat_service_sid friendly_name type permissions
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

  # One page of Conversations v1 service role resources, with its `meta` paging fields.
  class ConversationsV1ServiceRoleList
    include RawAttributes
    include V1Pageable

    attr_reader :roles

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @roles = (hash['roles'] || []).map { |h| ConversationsV1ServiceRole.from_hash(h) }
    end
  end

  # ConversationsV1ServiceUser — `US...`, scoped to a Service.
  class ConversationsV1ServiceUser
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid chat_service_sid role_sid identity friendly_name attributes
      is_online is_notifiable date_created date_updated url links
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

  # One page of Conversations v1 service user resources, with its `meta` paging fields.
  class ConversationsV1ServiceUserList
    include RawAttributes
    include V1Pageable

    attr_reader :users

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @users = (hash['users'] || []).map { |h| ConversationsV1ServiceUser.from_hash(h) }
    end
  end

  # ConversationsV1ServiceBinding — `BS...`, push-notification binding (read/delete only).
  class ConversationsV1ServiceBinding
    include RawAttributes

    ATTRIBUTES = %w[
      sid account_sid chat_service_sid credential_sid date_created date_updated
      endpoint identity binding_type message_types url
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

  # One page of Conversations v1 service binding resources, with its `meta` paging fields.
  class ConversationsV1ServiceBindingList
    include RawAttributes
    include V1Pageable

    attr_reader :bindings

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @bindings = (hash['bindings'] || []).map { |h| ConversationsV1ServiceBinding.from_hash(h) }
    end
  end

  # ConversationsV1ServiceConfiguration — per-service singleton (fetch+update).
  class ConversationsV1ServiceConfiguration
    include RawAttributes

    ATTRIBUTES = %w[
      chat_service_sid default_conversation_creator_role_sid
      default_conversation_role_sid default_chat_service_role_sid
      url links reachability_enabled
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

  # ConversationsV1ServiceNotification — per-service push-notification config singleton.
  class ConversationsV1ServiceNotification
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid new_message added_to_conversation
      removed_from_conversation log_enabled url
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

  # ConversationsV1ServiceWebhookConfiguration — per-service webhook config singleton.
  class ConversationsV1ServiceWebhookConfiguration
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid chat_service_sid pre_webhook_url post_webhook_url
      filters method url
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
end
