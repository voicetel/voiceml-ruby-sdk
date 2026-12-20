# frozen_string_literal: true

require_relative 'base'
require_relative '../models/recordings'
require_relative '../models/transcriptions'

module VoiceML
  # Account-scoped `/Recordings` operations.
  #
  # Per-call recording start/stop/list lives on {VoiceML::CallsResource} — this resource
  # handles the account-wide list, single-recording fetch (both metadata and audio),
  # and delete.
  class RecordingsResource < BaseResource
    LIST_FIELDS = {
      'DateCreated'   => :date_created,
      'DateCreated<'  => :date_created_lt,
      'DateCreated>'  => :date_created_gt,
      'CallSid'       => :call_sid,
      'ConferenceSid' => :conference_sid,
      'IncludeSoftDeleted' => :include_soft_deleted,
      'Page'          => :page,
      'PageSize'      => :page_size,
      'PageToken'     => :page_token
    }.freeze

    GET_FIELDS = {
      'IncludeSoftDeleted' => :include_soft_deleted
    }.freeze

    LIST_TRANSCRIPTIONS_FIELDS = {
      'DateCreated'  => :date_created,
      'DateCreated<' => :date_created_lt,
      'DateCreated>' => :date_created_gt,
      'Page'         => :page,
      'PageSize'     => :page_size,
      'PageToken'    => :page_token
    }.freeze

    # @return [VoiceML::RecordingList]
    def list(**kwargs)
      RecordingList.from_hash(
        @transport.request(:get, path('Recordings'), params: form_params(LIST_FIELDS, kwargs))
      )
    end

    # @yield [VoiceML::Recording]
    # @return [Enumerator<VoiceML::Recording>] when no block given
    def each(**kwargs, &block)
      return enum_for(:each, **kwargs) unless block

      page = list(**kwargs)
      loop do
        page.recordings.each(&block)
        nxt = next_page(page)
        break if nxt.nil?

        page = nxt
      end
    end

    # Fetch the metadata JSON for a recording.
    # @return [VoiceML::Recording]
    def get(recording_sid, **kwargs)
      params = form_params(GET_FIELDS, kwargs)
      Recording.from_hash(
        @transport.request(:get, path('Recordings', recording_sid), params: params.empty? ? nil : params)
      )
    end

    # Fetch the WAV audio for a recording.
    #
    # Three server delivery shapes are flattened into one result by following any 302
    # redirect to S3:
    # - `200 OK` — local file present.
    # - `302 Found` — archived to S3; the SDK follows the presigned URL.
    # - `410 Gone` — local file gone AND no S3 key. Raises `VoiceML::GoneError`.
    #
    # @param requested_channels [Integer, nil] `RequestedChannels`: `1` downmixes
    #   a dual-channel recording to mono; `2` keeps both channels.
    # @return [VoiceML::RecordingAudio]
    def get_audio(recording_sid, requested_channels: nil)
      params = {}
      params['RequestedChannels'] = requested_channels unless requested_channels.nil?
      status, content, headers = @transport.fetch_bytes(
        "#{path('Recordings', recording_sid, suffix: '')}.wav", params: params
      )
      content_type = headers['content-type']
      content_type = content_type.first if content_type.is_a?(Array)
      x_amz_id = headers['x-amz-id-2']
      RecordingAudio.new(
        sid: recording_sid,
        content: content,
        content_type: content_type || 'application/octet-stream',
        via_redirect: status == 200 && !x_amz_id.nil?
      )
    end

    # @return [nil]
    def delete(recording_sid)
      @transport.request(:delete, path('Recordings', recording_sid))
      nil
    end

    # --- Recording-scoped stored transcriptions ---

    # @return [VoiceML::TranscriptionList]
    def list_transcriptions(recording_sid, **kwargs)
      TranscriptionList.from_hash(
        @transport.request(:get, path('Recordings', recording_sid, 'Transcriptions'),
                           params: form_params(LIST_TRANSCRIPTIONS_FIELDS, kwargs))
      )
    end

    # @return [VoiceML::Transcription]
    def get_transcription(recording_sid, sid)
      Transcription.from_hash(
        @transport.request(:get, path('Recordings', recording_sid, 'Transcriptions', sid))
      )
    end

    # @return [nil]
    def delete_transcription(recording_sid, sid)
      @transport.request(:delete, path('Recordings', recording_sid, 'Transcriptions', sid))
      nil
    end
  end
end
