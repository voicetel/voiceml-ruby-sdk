# frozen_string_literal: true

require_relative 'base'
require_relative '../models/calls'
require_relative '../models/recordings'
require_relative '../models/streams'
require_relative '../models/siprec'
require_relative '../models/transcriptions'
require_relative '../models/diagnostics'
require_relative '../models/payments'
require_relative '../models/user_defined_messages'

module VoiceML
  # Operations on `/Calls` and call-scoped sub-resources (Recordings, Streams, Siprec,
  # Transcriptions, Notifications, Events, UserDefinedMessages and their subscriptions).
  #
  # All methods accept idiomatic snake_case keyword arguments — they're translated to
  # Twilio's PascalCase wire names internally.
  class CallsResource < BaseResource
    # Create-call form-field map (snake_case kwarg -> Twilio wire name).
    CREATE_FIELDS = {
      'To'                                    => :to,
      'From'                                  => :from,
      'Url'                                   => :url,
      'Method'                                => :method,
      'Twiml'                                 => :twiml,
      'ApplicationSid'                        => :application_sid,
      'FallbackUrl'                           => :fallback_url,
      'FallbackMethod'                        => :fallback_method,
      'StatusCallback'                        => :status_callback,
      'StatusCallbackMethod'                  => :status_callback_method,
      'StatusCallbackEvent'                   => :status_callback_event,
      'MachineDetection'                      => :machine_detection,
      'MachineDetectionTimeout'               => :machine_detection_timeout,
      'MachineDetectionSpeechThreshold'       => :machine_detection_speech_threshold,
      'MachineDetectionSpeechEndThreshold'    => :machine_detection_speech_end_threshold,
      'MachineDetectionSilenceTimeout'        => :machine_detection_silence_timeout,
      'AsyncAmdStatusCallback'                => :async_amd_status_callback,
      'AsyncAmdStatusCallbackMethod'          => :async_amd_status_callback_method,
      'Record'                                => :record,
      'RecordingStatusCallback'               => :recording_status_callback,
      'RecordingStatusCallbackMethod'         => :recording_status_callback_method,
      'RecordingStatusCallbackEvent'          => :recording_status_callback_event,
      'RecordingChannels'                     => :recording_channels,
      'RecordingTrack'                        => :recording_track,
      'Trim'                                  => :trim,
      'Timeout'                               => :timeout,
      'TimeLimit'                             => :time_limit,
      'SendDigits'                            => :send_digits,
      'CallerDisplayName'                     => :caller_display_name,
      'CallerId'                              => :caller_id,
      'ClientNotificationUrl'                 => :client_notification_url,
      'CallReason'                            => :call_reason,
      'SipAuthUsername'                       => :sip_auth_username,
      'SipAuthPassword'                       => :sip_auth_password,
      'Byoc'                                  => :byoc,
      'AsyncAmd'                              => :async_amd,
      'CallToken'                             => :call_token
    }.freeze

    UPDATE_FIELDS = {
      'Status'                => :status,
      'Twiml'                 => :twiml,
      'Url'                   => :url,
      'Method'                => :method,
      'FallbackUrl'           => :fallback_url,
      'FallbackMethod'        => :fallback_method,
      'StatusCallback'        => :status_callback,
      'StatusCallbackMethod'  => :status_callback_method,
      'StatusCallbackEvent'   => :status_callback_event
    }.freeze

    LIST_FIELDS = {
      'To'             => :to,
      'From'           => :from,
      'Status'         => :status,
      'ParentCallSid'  => :parent_call_sid,
      'StartTime'      => :start_time,
      'StartTime<'     => :start_time_lt,
      'StartTime>'     => :start_time_gt,
      'EndTime'        => :end_time,
      'EndTime<'       => :end_time_lt,
      'EndTime>'       => :end_time_gt,
      'Page'           => :page,
      'PageSize'       => :page_size,
      'PageToken'      => :page_token
    }.freeze

    LIST_RECORDINGS_FIELDS = {
      'DateCreated'   => :date_created,
      'DateCreated<'  => :date_created_lt,
      'DateCreated>'  => :date_created_gt,
      'Page'          => :page,
      'PageSize'      => :page_size,
      'PageToken'     => :page_token
    }.freeze

    LIST_STUB_PAGE_FIELDS = {
      'Page'      => :page,
      'PageSize'  => :page_size,
      'PageToken' => :page_token
    }.freeze

    LIST_NOTIFICATIONS_FIELDS = {
      'Page'          => :page,
      'PageSize'      => :page_size,
      'PageToken'     => :page_token,
      'Log'           => :log,
      'MessageDate'   => :message_date,
      'MessageDate<'  => :message_date_lt,
      'MessageDate>'  => :message_date_gt
    }.freeze

    START_RECORDING_FIELDS = {
      'RecordingMaxDuration'           => :recording_max_duration,
      'RecordingChannels'              => :recording_channels,
      'RecordingTrack'                 => :recording_track,
      'PlayBeep'                       => :play_beep,
      'RecordingStatusCallback'        => :recording_status_callback,
      'RecordingStatusCallbackMethod'  => :recording_status_callback_method,
      'RecordingStatusCallbackEvent'   => :recording_status_callback_event
    }.freeze

    UPDATE_RECORDING_FIELDS = {
      'Status'        => :status,
      'PauseBehavior' => :pause_behavior
    }.freeze

    START_STREAM_FIELDS = {
      'Url'                  => :url,
      'Track'                => :track,
      'Name'                 => :name,
      'StatusCallback'       => :status_callback,
      'StatusCallbackMethod' => :status_callback_method
    }.freeze

    START_SIPREC_FIELDS = {
      'Name'                 => :name,
      'ConnectorName'        => :connector_name,
      'Track'                => :track,
      'StatusCallback'       => :status_callback,
      'StatusCallbackMethod' => :status_callback_method
    }.freeze

    START_TRANSCRIPTION_FIELDS = {
      'Name'                        => :name,
      'Track'                       => :track,
      'LanguageCode'                => :language_code,
      'TranscriptionEngine'         => :transcription_engine,
      'ProfanityFilter'             => :profanity_filter,
      'PartialResults'              => :partial_results,
      'Hints'                       => :hints,
      'SpeechModel'                 => :speech_model,
      'EnableAutomaticPunctuation'  => :enable_automatic_punctuation,
      'IntelligenceService'         => :intelligence_service,
      'StatusCallbackUrl'           => :status_callback_url,
      'StatusCallbackMethod'        => :status_callback_method,
      'StatusCallbackEvents'        => :status_callback_events
    }.freeze

    START_PAYMENT_FIELDS = {
      'IdempotencyKey'         => :idempotency_key,
      'StatusCallback'         => :status_callback,
      'BankAccountType'        => :bank_account_type,
      'ChargeAmount'           => :charge_amount,
      'Currency'               => :currency,
      'Description'            => :description,
      'Input'                  => :input,
      'MinPostalCodeLength'    => :min_postal_code_length,
      'Parameter'              => :parameter,
      'PaymentConnector'       => :payment_connector,
      'PaymentMethod'          => :payment_method,
      'PostalCode'             => :postal_code,
      'SecurityCode'           => :security_code,
      'Timeout'                => :timeout,
      'TokenType'              => :token_type,
      'ValidCardTypes'         => :valid_card_types,
      'RequireMatchingInputs'  => :require_matching_inputs,
      'Confirmation'           => :confirmation
    }.freeze

    UPDATE_PAYMENT_FIELDS = {
      'IdempotencyKey' => :idempotency_key,
      'StatusCallback' => :status_callback,
      'Capture'        => :capture,
      'Status'         => :status
    }.freeze

    USER_DEFINED_MESSAGE_FIELDS = {
      'Content' => :content,
      'IdempotencyKey' => :idempotency_key
    }.freeze

    USER_DEFINED_MESSAGE_SUBSCRIPTION_FIELDS = {
      'Callback' => :callback,
      'IdempotencyKey' => :idempotency_key,
      'Method' => :method
    }.freeze

    # @return [VoiceML::CallList]
    def list(**kwargs)
      data = @transport.request(:get, path('Calls'), params: form_params(LIST_FIELDS, kwargs))
      CallList.from_hash(data)
    end

    # Walk every page of /Calls and yield each Call, following the envelope's
    # `next_page_uri` verbatim (path + query, including its `PageToken`).
    # Returns an Enumerator when called without a block; stopping early makes
    # no further requests.
    #
    # @yield [VoiceML::Call]
    # @return [Enumerator<VoiceML::Call>] when no block given
    def each(**kwargs, &block)
      return enum_for(:each, **kwargs) unless block

      page = list(**kwargs)
      loop do
        page.calls.each(&block)
        nxt = next_page(page)
        break if nxt.nil?

        page = nxt
      end
    end

    # Create a new outbound call.
    #
    # Pass at most one of `url:` / `twiml:` / `application_sid:` (Twiml wins if multiple are set
    # — Twilio's documented precedence).
    #
    # `time_limit:` caps the call duration in seconds (max 14400; the server rejects
    # an explicit 0, and a negative value disables the limit).
    #
    # @return [VoiceML::Call]
    def create(**kwargs)
      data = @transport.request(:post, path('Calls'), form: form_params(CREATE_FIELDS, kwargs))
      Call.from_hash(data)
    end

    # @return [VoiceML::Call]
    def get(call_sid)
      data = @transport.request(:get, path('Calls', call_sid))
      Call.from_hash(data)
    end

    # @return [VoiceML::Call]
    def update(call_sid, **kwargs)
      data = @transport.request(:post, path('Calls', call_sid),
                                form: form_params(UPDATE_FIELDS, kwargs))
      Call.from_hash(data)
    end

    # @return [nil]
    def delete(call_sid)
      @transport.request(:delete, path('Calls', call_sid))
      nil
    end

    # --- Call-scoped Recordings ---

    # @return [VoiceML::RecordingList]
    def list_recordings(call_sid, **kwargs)
      RecordingList.from_hash(
        @transport.request(:get, path('Calls', call_sid, 'Recordings'),
                           params: form_params(LIST_RECORDINGS_FIELDS, kwargs))
      )
    end

    # @return [VoiceML::Recording]
    def start_recording(call_sid, **kwargs)
      data = @transport.request(:post, path('Calls', call_sid, 'Recordings'),
                                form: form_params(START_RECORDING_FIELDS, kwargs))
      Recording.from_hash(data)
    end

    # @return [VoiceML::Recording]
    def get_recording(call_sid, recording_sid)
      Recording.from_hash(
        @transport.request(:get, path('Calls', call_sid, 'Recordings', recording_sid))
      )
    end

    # @param status [String] one of "in-progress", "paused", "stopped".
    # @param pause_behavior [String, nil] how a paused recording treats silence
    #   (e.g. "skip" — see the API docs for `PauseBehavior`).
    # @return [VoiceML::Recording]
    def update_recording(call_sid, recording_sid, status:, pause_behavior: nil)
      data = @transport.request(:post, path('Calls', call_sid, 'Recordings', recording_sid),
                                form: form_params(UPDATE_RECORDING_FIELDS,
                                                  { status: status, pause_behavior: pause_behavior }))
      Recording.from_hash(data)
    end

    # @return [nil]
    def delete_recording(call_sid, recording_sid)
      @transport.request(:delete, path('Calls', call_sid, 'Recordings', recording_sid))
      nil
    end

    # --- Streams ---
    #
    # Only start (`POST …/Streams`) and stop (`POST …/Streams/{Sid}`) exist;
    # the list/fetch GETs were removed from the API (the server answers
    # 405 / error code 20004 for them).

    # @return [VoiceML::Stream]
    def start_stream(call_sid, **kwargs)
      data = @transport.request(:post, path('Calls', call_sid, 'Streams'),
                                form: form_params(START_STREAM_FIELDS, kwargs))
      Stream.from_hash(data)
    end

    # @return [VoiceML::Stream]
    def stop_stream(call_sid, stream_sid)
      data = @transport.request(:post, path('Calls', call_sid, 'Streams', stream_sid),
                                form: { 'Status' => 'stopped' })
      Stream.from_hash(data)
    end

    # --- SIPREC ---
    #
    # Only start (`POST …/Siprec`) and stop (`POST …/Siprec/{Sid}`) exist; the
    # list/fetch GETs were removed from the API (405 / 20004).

    # @return [VoiceML::SiprecSession]
    def start_siprec(call_sid, **kwargs)
      data = @transport.request(:post, path('Calls', call_sid, 'Siprec'),
                                form: form_params(START_SIPREC_FIELDS, kwargs))
      SiprecSession.from_hash(data)
    end

    # @return [VoiceML::SiprecSession]
    def stop_siprec(call_sid, siprec_sid)
      data = @transport.request(:post, path('Calls', call_sid, 'Siprec', siprec_sid),
                                form: { 'Status' => 'stopped' })
      SiprecSession.from_hash(data)
    end

    # --- Transcriptions ---
    #
    # Only start (`POST …/Transcriptions`) and stop (`POST …/Transcriptions/{Sid}`)
    # exist on the live call; the list/fetch GETs were removed from the API
    # (405 / 20004). Stored-recording transcriptions live on
    # {VoiceML::RecordingsResource} and {VoiceML::TranscriptionsResource}.

    # Start real-time transcription on the live call. The events webhook kwarg is
    # `status_callback_url:` (wire `StatusCallbackUrl`); `status_callback_method:` /
    # `status_callback_events:` keep their plural wire names. `speech_model:`,
    # `enable_automatic_punctuation:` and `intelligence_service:` tune the engine.
    #
    # @return [VoiceML::CallTranscription]
    def start_transcription(call_sid, **kwargs)
      data = @transport.request(:post, path('Calls', call_sid, 'Transcriptions'),
                                form: form_params(START_TRANSCRIPTION_FIELDS, kwargs))
      CallTranscription.from_hash(data)
    end

    # @return [VoiceML::CallTranscription]
    def stop_transcription(call_sid, transcription_sid)
      data = @transport.request(:post,
                                path('Calls', call_sid, 'Transcriptions', transcription_sid),
                                form: { 'Status' => 'stopped' })
      CallTranscription.from_hash(data)
    end

    # --- Notifications / Events (compat stubs) ---

    # @return [VoiceML::NotificationsList]
    def list_notifications(call_sid, **kwargs)
      NotificationsList.from_hash(
        @transport.request(:get, path('Calls', call_sid, 'Notifications'),
                           params: form_params(LIST_NOTIFICATIONS_FIELDS, kwargs))
      )
    end

    # @return [Hash]
    def get_notification(call_sid, notification_sid)
      Notification.from_hash(@transport.request(:get, path('Calls', call_sid, 'Notifications', notification_sid)))
    end

    # @return [VoiceML::EventsList]
    def list_events(call_sid, **kwargs)
      EventsList.from_hash(
        @transport.request(:get, path('Calls', call_sid, 'Events'),
                           params: form_params(LIST_STUB_PAGE_FIELDS, kwargs))
      )
    end

    # Send a user-defined message on an in-progress call.
    # @return [VoiceML::UserDefinedMessage]
    def send_user_defined_message(call_sid, content:, idempotency_key: nil)
      UserDefinedMessage.from_hash(
        @transport.request(:post, path('Calls', call_sid, 'UserDefinedMessages'),
                           form: form_params(USER_DEFINED_MESSAGE_FIELDS,
                                             { content: content, idempotency_key: idempotency_key }))
      )
    end

    # Subscribe a webhook to user-defined messages on an in-progress call.
    # @return [VoiceML::UserDefinedMessageSubscription]
    def create_user_defined_message_subscription(call_sid, callback:, **kwargs)
      UserDefinedMessageSubscription.from_hash(
        @transport.request(:post, path('Calls', call_sid, 'UserDefinedMessageSubscriptions'),
                           form: form_params(USER_DEFINED_MESSAGE_SUBSCRIPTION_FIELDS,
                                             kwargs.merge(callback: callback)))
      )
    end

    # Remove a user-defined-message subscription from a call.
    # @return [nil]
    def delete_user_defined_message_subscription(call_sid, subscription_sid)
      @transport.request(:delete,
                         path('Calls', call_sid, 'UserDefinedMessageSubscriptions', subscription_sid))
      nil
    end

    # --- Payments (the REST companion to the `<Pay>` TwiML verb) ---

    # Begin a `<Pay>` session on the live call. Returns the freshly-minted
    # CallPayment. Returns 403 when the tenant is not `pay_enabled` or has no
    # `stripe_secret_key` configured.
    #
    # `idempotency_key:` and `status_callback:` are required. Repeating an
    # idempotency key replays the original resource.
    #
    # @return [VoiceML::CallPayment]
    def start_payment(call_sid, idempotency_key:, status_callback:, **kwargs)
      data = @transport.request(:post, path('Calls', call_sid, 'Payments'),
                                form: form_params(START_PAYMENT_FIELDS,
                                                  kwargs.merge(idempotency_key: idempotency_key,
                                                               status_callback: status_callback)))
      CallPayment.from_hash(data)
    end

    # Advance or terminate an existing Pay session. `status: "complete"`
    # captures the collected fields; `status: "cancel"` aborts the session.
    # `capture: ...` tells the runtime which input the user is about to type
    # next.
    #
    # @return [VoiceML::CallPayment]
    def update_payment(call_sid, payment_sid, idempotency_key:, status_callback:, **kwargs)
      data = @transport.request(:post, path('Calls', call_sid, 'Payments', payment_sid),
                                form: form_params(UPDATE_PAYMENT_FIELDS,
                                                  kwargs.merge(idempotency_key: idempotency_key,
                                                               status_callback: status_callback)))
      CallPayment.from_hash(data)
    end
  end
end
