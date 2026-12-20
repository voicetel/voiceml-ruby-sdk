# frozen_string_literal: true

require_relative 'base'
require_relative '../models/conferences'
require_relative '../models/recordings'

module VoiceML
  # Operations on `/Conferences` and their participants/recordings.
  class ConferencesResource < BaseResource
    UPDATE_FIELDS = {
      'Status'         => :status,
      'AnnounceUrl'    => :announce_url,
      'AnnounceMethod' => :announce_method
    }.freeze

    UPDATE_PARTICIPANT_FIELDS = {
      'Muted' => :muted,
      'Hold'  => :hold,
      'HoldUrl' => :hold_url,
      'HoldMethod' => :hold_method,
      'AnnounceUrl' => :announce_url,
      'AnnounceMethod' => :announce_method,
      'BeepOnExit' => :beep_on_exit,
      'EndConferenceOnExit' => :end_conference_on_exit,
      'Coaching' => :coaching,
      'CallSidToCoach' => :call_sid_to_coach
    }.freeze

    LIST_FIELDS = {
      'FriendlyName' => :friendly_name,
      'Status'       => :status,
      'DateCreated'  => :date_created,
      'DateCreated<' => :date_created_lt,
      'DateCreated>' => :date_created_gt,
      'DateUpdated'  => :date_updated,
      'DateUpdated<' => :date_updated_lt,
      'DateUpdated>' => :date_updated_gt,
      'Page'         => :page,
      'PageSize'     => :page_size,
      'PageToken'    => :page_token
    }.freeze

    CREATE_PARTICIPANT_FIELDS = {
      'From'                            => :from,
      'To'                              => :to,
      'Label'                           => :label,
      'Muted'                           => :muted,
      'StartConferenceOnEnter'          => :start_conference_on_enter,
      'EndConferenceOnExit'             => :end_conference_on_exit,
      'CallSidToCoach'                  => :call_sid_to_coach,
      'ClientNotificationUrl'           => :client_notification_url,
      'Coaching'                        => :coaching,
      'TimeLimit'                       => :time_limit,
      'Timeout'                         => :timeout,
      'StatusCallback'                  => :status_callback,
      'StatusCallbackMethod'            => :status_callback_method,
      'StatusCallbackEvent'             => :status_callback_event,
      'ConferenceStatusCallback'        => :conference_status_callback,
      'ConferenceStatusCallbackMethod'  => :conference_status_callback_method,
      'ConferenceStatusCallbackEvent'   => :conference_status_callback_event,
      'Beep'                            => :beep,
      'WaitUrl'                         => :wait_url,
      'WaitMethod'                      => :wait_method,
      'MaxParticipants'                 => :max_participants,
      'Record'                          => :record,
      'RecordingChannels'               => :recording_channels,
      'RecordingTrack'                  => :recording_track,
      'RecordingStatusCallback'         => :recording_status_callback,
      'RecordingStatusCallbackMethod'   => :recording_status_callback_method,
      'Trim'                            => :trim,
      'ConferenceRecord'                => :conference_record,
      'ConferenceTrim'                  => :conference_trim,
      'ConferenceRecordingStatusCallback' => :conference_recording_status_callback,
      'ConferenceRecordingStatusCallbackMethod' => :conference_recording_status_callback_method,
      'ConferenceRecordingStatusCallbackEvent' => :conference_recording_status_callback_event,
      'MachineDetection'                => :machine_detection,
      'MachineDetectionTimeout'         => :machine_detection_timeout,
      'MachineDetectionSpeechThreshold' => :machine_detection_speech_threshold,
      'MachineDetectionSpeechEndThreshold' => :machine_detection_speech_end_threshold,
      'MachineDetectionSilenceTimeout'  => :machine_detection_silence_timeout,
      'AmdStatusCallback'               => :amd_status_callback,
      'AmdStatusCallbackMethod'         => :amd_status_callback_method
    }.freeze

    UPDATE_RECORDING_FIELDS = {
      'Status'        => :status,
      'PauseBehavior' => :pause_behavior
    }.freeze

    START_RECORDING_FIELDS = {
      'RecordingStatusCallback'       => :recording_status_callback,
      'RecordingStatusCallbackMethod' => :recording_status_callback_method,
      'RecordingStatusCallbackEvent'  => :recording_status_callback_event
    }.freeze

    LIST_PARTICIPANTS_FIELDS = {
      'Muted'    => :muted,
      'Hold'     => :hold,
      'Coaching' => :coaching,
      'Page'     => :page,
      'PageSize' => :page_size,
      'PageToken' => :page_token
    }.freeze

    LIST_CALL_RECORDINGS_FIELDS = {
      'DateCreated'   => :date_created,
      'DateCreated<'  => :date_created_lt,
      'DateCreated>'  => :date_created_gt,
      'Page'          => :page,
      'PageSize'      => :page_size,
      'PageToken'     => :page_token
    }.freeze

    # @return [VoiceML::ConferenceList]
    def list(**kwargs)
      ConferenceList.from_hash(
        @transport.request(:get, path('Conferences'), params: form_params(LIST_FIELDS, kwargs))
      )
    end

    # @yield [VoiceML::Conference]
    # @return [Enumerator<VoiceML::Conference>] when no block given
    def each(**kwargs, &block)
      return enum_for(:each, **kwargs) unless block

      page = list(**kwargs)
      loop do
        page.conferences.each(&block)
        nxt = next_page(page)
        break if nxt.nil?

        page = nxt
      end
    end

    # @return [VoiceML::Conference]
    def get(conference_sid)
      Conference.from_hash(@transport.request(:get, path('Conferences', conference_sid)))
    end

    # Update a conference: `status: "completed"` ends it; `announce_url:`
    # (with `announce_method:`) plays audio or runs TwiML to every participant.
    # Every field is optional.
    # @return [VoiceML::Conference]
    def update(conference_sid, **kwargs)
      data = @transport.request(:post, path('Conferences', conference_sid),
                                form: form_params(UPDATE_FIELDS, kwargs))
      Conference.from_hash(data)
    end

    # End a live conference: {#update} with `status: "completed"` (the only
    # status the API accepts). Other {#update} kwargs pass through.
    # @return [VoiceML::Conference]
    def end_conference(conference_sid, status: 'completed', **kwargs)
      update(conference_sid, **kwargs, status: status)
    end

    # --- Participants ---

    # @return [VoiceML::ParticipantList]
    def list_participants(conference_sid, **kwargs)
      ParticipantList.from_hash(
        @transport.request(:get, path('Conferences', conference_sid, 'Participants'),
                           params: form_params(LIST_PARTICIPANTS_FIELDS, kwargs))
      )
    end

    # @return [VoiceML::Participant]
    def get_participant(conference_sid, call_sid)
      Participant.from_hash(
        @transport.request(:get, path('Conferences', conference_sid, 'Participants', call_sid))
      )
    end

    # Update a participant: mute (`muted:`), hold with optional hold music
    # (`hold:`, `hold_url:`, `hold_method:`), play an announcement
    # (`announce_url:`, `announce_method:`), coaching (`coaching:`,
    # `call_sid_to_coach:`) and exit behaviour (`beep_on_exit:`,
    # `end_conference_on_exit:`).
    # @return [VoiceML::Participant]
    def update_participant(conference_sid, call_sid, **kwargs)
      data = @transport.request(
        :post,
        path('Conferences', conference_sid, 'Participants', call_sid),
        form: form_params(UPDATE_PARTICIPANT_FIELDS, kwargs)
      )
      Participant.from_hash(data)
    end

    # @return [nil]
    def kick_participant(conference_sid, call_sid)
      @transport.request(:delete,
                         path('Conferences', conference_sid, 'Participants', call_sid))
      nil
    end

    # Dial a leg into a conference. `status_callback*:` kwargs fire on participant-leg
    # state changes; `conference_status_callback*:` fire on conference-level state
    # changes (e.g. `conference-status-callback-event: start,end`). The
    # participant can be recorded (`record:`, `recording_*:`, `trim:`), the
    # conference it creates configured (`beep:`, `wait_url:`, `max_participants:`,
    # `conference_record:`, `conference_trim:`, `conference_recording_*:`), and
    # its answerer classified asynchronously (`machine_detection*:`,
    # `amd_status_callback*:`).
    # @return [VoiceML::Participant]
    def create_participant(conference_sid, from:, to:, **kwargs)
      kwargs = kwargs.merge(from: from, to: to)
      data = @transport.request(
        :post,
        path('Conferences', conference_sid, 'Participants'),
        form: form_params(CREATE_PARTICIPANT_FIELDS, kwargs)
      )
      Participant.from_hash(data)
    end

    # --- Recordings ---

    # @return [VoiceML::RecordingList]
    def list_recordings(conference_sid, **kwargs)
      RecordingList.from_hash(
        @transport.request(:get, path('Conferences', conference_sid, 'Recordings'),
                           params: form_params(LIST_CALL_RECORDINGS_FIELDS, kwargs))
      )
    end

    # Start recording a conference. The conference-scoped create accepts only
    # the recording status callback fields (per-call recording start, with the
    # full field set, lives on {VoiceML::CallsResource#start_recording}).
    #
    # @return [VoiceML::Recording]
    def start_recording(conference_sid, **kwargs)
      data = @transport.request(
        :post,
        path('Conferences', conference_sid, 'Recordings'),
        form: form_params(START_RECORDING_FIELDS, kwargs)
      )
      Recording.from_hash(data)
    end

    # @return [VoiceML::Recording]
    def get_recording(conference_sid, recording_sid)
      Recording.from_hash(
        @transport.request(:get, path('Conferences', conference_sid, 'Recordings', recording_sid))
      )
    end

    # @param status [String] one of "in-progress", "paused", "stopped".
    # @param pause_behavior [String, nil] how a paused recording treats silence
    #   (e.g. "skip" — see the API docs for `PauseBehavior`).
    # @return [VoiceML::Recording]
    def update_recording(conference_sid, recording_sid, status:, pause_behavior: nil)
      data = @transport.request(
        :post,
        path('Conferences', conference_sid, 'Recordings', recording_sid),
        form: form_params(UPDATE_RECORDING_FIELDS,
                          { status: status, pause_behavior: pause_behavior })
      )
      Recording.from_hash(data)
    end

    # @return [nil]
    def delete_recording(conference_sid, recording_sid)
      @transport.request(:delete, path('Conferences', conference_sid, 'Recordings', recording_sid))
      nil
    end
  end
end
