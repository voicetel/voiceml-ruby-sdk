# frozen_string_literal: true

require_relative 'common'
require_relative 'voice_v1' # V1Pageable lives here; Assistants v1 reuses the same `meta` envelope

module VoiceML
  # Assistants v1 (`/v1/Assistants`, `/v1/Tools`, `/v1/Knowledge`, `/v1/Sessions`,
  # `/v1/Policies`) — Twilio AI-Assistants surface. Same /v1 conventions as Voice v1
  # and Conversations v1: Basic-auth account resolution, ISO-8601 dates, `meta`
  # list envelope (V1Pageable). 7 families for v0.9.1:
  #   - Assistant (aia_asst_...)
  #   - Tool (aia_tool_...) + ToolWithPolicies fetch shape
  #   - Knowledge (aia_know_...) + KnowledgeStatus + KnowledgeChunk
  #   - Session
  #   - Message (aia_msg_...) + SendMessageResponse
  #   - Feedback (aia_fdbk_...)
  #   - Policy (aia_plcy_...)

  # AssistantsV1Assistant — `aia_asst_...`. Used by list/create/update/delete responses.
  class AssistantsV1Assistant
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid customer_ai id model name owner url personality_prompt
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

  # One page of Assistants v1 assistant resources, with its `meta` paging fields.
  class AssistantsV1AssistantList
    include RawAttributes
    include V1Pageable

    attr_reader :assistants

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @assistants = (hash['assistants'] || []).map { |h| AssistantsV1Assistant.from_hash(h) }
    end
  end

  # AssistantsV1AssistantWithToolsAndKnowledge — fetch-one shape that includes the
  # attached tools and knowledge arrays inline.
  class AssistantsV1AssistantWithToolsAndKnowledge
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid customer_ai id model name owner url personality_prompt
      date_created date_updated tools knowledge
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

  # AssistantsV1Tool — `aia_tool_...`.
  class AssistantsV1Tool
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid description enabled id meta name requires_auth type url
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

  # One page of Assistants v1 tool resources, with its `meta` paging fields.
  class AssistantsV1ToolList
    include RawAttributes
    include V1Pageable

    attr_reader :tools

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @tools = (hash['tools'] || []).map { |h| AssistantsV1Tool.from_hash(h) }
    end
  end

  # AssistantsV1ToolWithPolicies — fetch-one shape that includes the policies array inline.
  class AssistantsV1ToolWithPolicies
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid description enabled id meta name requires_auth type url
      date_created date_updated policies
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

  # AssistantsV1Knowledge — `aia_know_...`.
  class AssistantsV1Knowledge
    include RawAttributes

    ATTRIBUTES = %w[
      account_sid description id knowledge_source_details name status type url
      embedding_model date_created date_updated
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

  # One page of Assistants v1 knowledge resources, with its `meta` paging fields.
  class AssistantsV1KnowledgeList
    include RawAttributes
    include V1Pageable

    attr_reader :knowledge

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @knowledge = (hash['knowledge'] || []).map { |h| AssistantsV1Knowledge.from_hash(h) }
    end
  end

  # AssistantsV1KnowledgeStatus — read-only ingestion status snapshot.
  class AssistantsV1KnowledgeStatus
    include RawAttributes

    ATTRIBUTES = %w[account_sid status last_status date_updated].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # AssistantsV1KnowledgeChunk — single retrieved chunk of indexed Knowledge content.
  class AssistantsV1KnowledgeChunk
    include RawAttributes

    ATTRIBUTES = %w[account_sid content metadata date_created date_updated].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # One page of Assistants v1 knowledge chunk resources, with its `meta` paging fields.
  class AssistantsV1KnowledgeChunkList
    include RawAttributes
    include V1Pageable

    attr_reader :chunks

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @chunks = (hash['chunks'] || []).map { |h| AssistantsV1KnowledgeChunk.from_hash(h) }
    end
  end

  # AssistantsV1Session — a chat session between an identity and an Assistant.
  class AssistantsV1Session
    include RawAttributes

    ATTRIBUTES = %w[
      id account_sid assistant_id verified identity date_created date_updated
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

  # One page of Assistants v1 session resources, with its `meta` paging fields.
  class AssistantsV1SessionList
    include RawAttributes
    include V1Pageable

    attr_reader :sessions

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @sessions = (hash['sessions'] || []).map { |h| AssistantsV1Session.from_hash(h) }
    end
  end

  # AssistantsV1Message — `aia_msg_...`. One message in an Assistant session.
  class AssistantsV1Message
    include RawAttributes

    ATTRIBUTES = %w[
      id account_sid assistant_id session_id identity role content meta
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

  # One page of Assistants v1 message resources, with its `meta` paging fields.
  class AssistantsV1MessageList
    include RawAttributes
    include V1Pageable

    attr_reader :messages

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @messages = (hash['messages'] || []).map { |h| AssistantsV1Message.from_hash(h) }
    end
  end

  # AssistantsV1SendMessageResponse — POST /v1/Assistants/{id}/Messages return shape.
  # Distinct from AssistantsV1Message: carries the model's reply body + flag/abort signals.
  class AssistantsV1SendMessageResponse
    include RawAttributes

    ATTRIBUTES = %w[status flagged aborted session_id account_sid body error].freeze
    attr_reader(*ATTRIBUTES.map(&:to_sym))

    def initialize(attrs = {})
      @raw_attributes = attrs
      ATTRIBUTES.each { |f| instance_variable_set("@#{f}", attrs.key?(f) ? attrs[f] : attrs[f.to_sym]) }
    end

    def self.from_hash(hash)
      hash.nil? ? nil : new(hash)
    end
  end

  # AssistantsV1Feedback — `aia_fdbk_...`. Numeric score + text feedback on a message.
  class AssistantsV1Feedback
    include RawAttributes

    ATTRIBUTES = %w[
      assistant_id id account_sid user_sid message_id score session_id text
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

  # One page of Assistants v1 feedback resources, with its `meta` paging fields.
  class AssistantsV1FeedbackList
    include RawAttributes
    include V1Pageable

    attr_reader :feedbacks

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @feedbacks = (hash['feedbacks'] || []).map { |h| AssistantsV1Feedback.from_hash(h) }
    end
  end

  # AssistantsV1Policy — `aia_plcy_...`. Read-only — listed under /v1/Policies (filterable
  # by ToolId/KnowledgeId) and embedded inline on Tool fetch responses.
  class AssistantsV1Policy
    include RawAttributes

    ATTRIBUTES = %w[
      id name description account_sid user_sid type policy_details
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

  # One page of Assistants v1 policy resources, with its `meta` paging fields.
  class AssistantsV1PolicyList
    include RawAttributes
    include V1Pageable

    attr_reader :policies

    def initialize(hash = {})
      @raw_attributes = hash
      assign_meta_fields(hash)
      @policies = (hash['policies'] || []).map { |h| AssistantsV1Policy.from_hash(h) }
    end
  end
end
