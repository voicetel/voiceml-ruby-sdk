# Changelog

## [Unreleased]

### Changed

- Update the development lockfile to `hashdiff` 2.0.1, `json` 3.3.2, and
  `rexml` 3.5.2.
- Add Ruby 4.0 to the test matrix while retaining Ruby 3.3 and 3.4.

## [0.9.25] - 2027-01-01

Built against canonical OpenAPI 0.9.25 (207 paths, 366 operations).

### Changed

- Synchronized the normalized vendored public OpenAPI fixture with canonical
  0.9.25 (canonical JSON SHA-256 `39ff1d105e50da0d04ead719b9fb1c06e90fe6fb63c8c2287df3b3fff280881e`;
  vendored fixture SHA-256 `8bbf111270a6b96bef207a575af55cb628ae8202ba4e83ef6baa8f373e0970fc`;
  YAML SHA-256 `891d787202e4bfec363cc5353dc397c304063b9d56ad7afdcfd72d9721fc02b1`).
  The Conversations service webhook configuration `method` is nullable and its
  enum is `GET`, `POST`, or `null`; the existing model already preserves `nil`.
  Diagnostic provider reads and SIP `DomainName` remain source-only. No
  operations or runtime behavior changed.

## [0.9.24] - 2027-01-01

Built against canonical OpenAPI 0.9.24 (207 paths, 366 operations).

### Changed

- Synchronized the vendored public OpenAPI fixture byte-for-byte with canonical
  0.9.24 (JSON SHA-256 `1b13ef740d5339fbc88f347c3b9e45e3645651fa9f03b093f019736fdc95472d`;
  YAML SHA-256 `aef2d9858456381e726ab8d5f24386ab0671039efdc06a263770b272042bbe9b`),
  including the Balance field description corrections. No operations or runtime
  behavior changed.

## [0.9.22] - 2026-12-26

Built against canonical OpenAPI 0.9.22 (205 paths, 364 operations).

### Added

- `client.sip.domains.fetch_message_waiting(domain_sid, username)`,
  `update_message_waiting(domain_sid, username, new_messages:, old_messages:)`
  and `delete_message_waiting(domain_sid, username)`, plus the
  `SipMessageWaiting` model, for the VoiceML extension
  `GET`/`POST`/`DELETE /2010-04-01/Accounts/{AccountSid}/SIP/Domains/{DomainSid}/MessageWaiting/{Username}.json`
  (`sip_message_waiting.*`). POST accepts whole-number counts 0-99999; at
  least one should be supplied.

### Changed

- Synchronized the vendored public OpenAPI fixture with canonical 0.9.22
  (canonical snapshot SHA-256 `3c3a1f2c93ff9c1ac8c3fd2fec95cdf1da0bf1ed0627dbb9bba347ac02886266`;
  vendored fixture SHA-256 `2475aaa684b36d134e0a7fec817b881ef3a1d55ff48561fa0ebdf1d6db12624b`),
  covering 205 paths and 364 operations.

## [0.9.21] - 2026-12-25

Built against canonical OpenAPI 0.9.21 (204 paths, 361 operations).

### Added

- `client.voice_v2_recording_configurations` with `create`, `fetch` (by id or
  unique name), `list` (`page_size:`/`page_token:`, `content`/`meta` envelope),
  `update` (full replace) and `delete` for `/v2/Configurations/Recording` and
  `/v2/Configurations/Recording/{IdOrUniqueName}` on the default host with JSON
  request bodies, plus typed models for configurations and nested blocks.

### Changed

- Synchronized the vendored public OpenAPI fixture with canonical 0.9.21
  (canonical snapshot SHA-256 `08a01232fad6d3ee6d64f2e942b57b9b8e1de25ea8f6cac6e9dbee6640c07018`;
  vendored fixture SHA-256 `dc90b51a09f7e524ef03901327b356a29221bc6bad7427c14e0e2e88228a5c69`),
  covering 204 paths and 361 operations.

## [0.9.20] - 2026-12-24

Built against canonical OpenAPI 0.9.20 (202 paths, 356 operations).

### Added

- `client.sip.credential_lists.delete_provision_code(credential_list_sid, credential_sid, provision_code_sid)`
  revokes a device provisioning activation code with
  `DELETE /2010-04-01/Accounts/{AccountSid}/SIP/CredentialLists/{CredentialListSid}/Credentials/{Sid}/ProvisionCodes/{ProvisionCodeSid}.json`.
  The request has no body, a 204 response returns `nil`, and an unknown,
  foreign, mismatched, or already-revoked code uses the canonical 404 error.

### Changed

- Synchronized the vendored public OpenAPI fixture with canonical 0.9.20
  (canonical snapshot SHA-256 `7f67ea08224056f2c0c42935ed27a88c308690185a56cbe253c75d6408599dda`;
  vendored fixture SHA-256 `d1db8af1c775f0d4820dc42275024baf17533f60e616cb04aa92a5752fbf0260`),
  covering 202 paths and 356 operations.

## [0.9.19] - 2026-12-23

This release includes the canonical 0.9.19 API changes.

### Changed

- Service-scoped Bindings list now accepts repeatable `BindingType` and `Identity`
  query parameters, encoded as repeated form fields.
- Conversations error and 202 responses are documented more precisely.
- Synchronized the vendored public OpenAPI fixture with canonical 0.9.19
  (canonical snapshot SHA-256 `a6522c9861e87cfa445d066b4669bf15bcba15aa58a0580cdf0ec21740771406`;
  vendored fixture SHA-256 `c205ab88f6a5c0c87e91be1a92cfa1873145963c22f244277c674f076030ea00`),
  covering 201 paths and 355 operations.

## [0.9.18] - 2026-12-23

This release includes the canonical 0.9.18 API changes.

### Changed

- Messaging Service `inbound_request_url`, `fallback_url`, and `status_callback`
  are nullable until a request names them.
- Messaging Service responses now include `links` and
  `us_app_to_person_registered`.
- Synchronized the vendored public OpenAPI fixture with canonical 0.9.18
  (canonical snapshot SHA-256 `fc6d20a8236c8d7811d8d9248cab55c6265654582e135c7bdc02adbe6cd5a47c`;
  vendored fixture SHA-256 `ef341c7028efe37568ae24e171aec9a6c1df06e9ef29768dad10357c26084eb1`),
  covering 201 paths and 355 operations.

## [0.9.17] - 2026-12-22

Built against canonical OpenAPI 0.9.17 (201 paths, 355 operations).

### Changed

- Archive deletion (`DELETE /v1/Archives/{Date}/Calls/{Sid}`) is documented as
  asynchronous: a 204 acknowledges the deletion and the archive files are
  rewritten asynchronously. The operation also documents a 503 response when
  archive deletion is not configured on the deployment.
- `GET /v1/Exports/Calls/Days` documents a 404 response when the deployment has
  no exported-day store.

## [0.9.16] - 2026-12-22

Built against the canonical OpenAPI 0.9.16 contract (201 paths, 355 operations;
SHA-256 `7c12f4e936b6905174dfcddd998a8d61d9882e025eb0220715269d88f8e8eff1`).
Idempotency-key coverage remains 55 operations.

### Added
- Account- and service-scoped Conversation webhook `create_webhook` and
  `update_webhook` accept `configuration_filters:`, `configuration_triggers:`
  and `configuration_replay_after:`. Arrays use repeated dotted form keys.

### Breaking changes
- `ConversationsV1ConfigAddressList#addresses` is renamed to
  `#address_configurations`, decoded from the required `address_configurations`
  response array.

### Changed
- Account and service Conversation Message Receipt `status` readers accept
  `nil`, matching the response contract.
- The SIP provisioning-code example is now the valid nine-character
  `AB23-CDEF`; tests assert its pattern and exact minimum/maximum length.

## [0.9.15] - 2026-12-22

Built against the canonical OpenAPI 0.9.15 contract (201 paths, 355 operations).

### Added
- `client.conversations_v1.services.scope(service_sid)` adds
  `fetch_user_conversation`, `update_user_conversation` and
  `delete_user_conversation` for service-scoped User Conversations. Updates
  accept optional `last_read_message_index:`, `last_read_timestamp:` and
  `notification_level:` (`default` or `muted`) form fields.

## [0.9.14] - 2026-12-22

Built against the canonical OpenAPI 0.9.14 contract (200 paths, 352 operations).

### Added
- Account Conversations and service scopes add
  `fetch_message_channel_metadata(conversation_sid, message_sid)`, returning
  `ConversationsV1ConversationMessageChannelMetadata` with nullable channel
  type, data and resource identifiers.

## [0.9.13] - 2026-12-22

Built against the canonical OpenAPI 0.9.13 contract (198 paths, 350 operations;
SHA-256 `ea1344b9994190cd4c3047341c7a217283b16978b6412d8f56030abd24395612`).

### Added
- `client.sip.credential_lists.create_provision_code(credential_list_sid, credential_sid, domain:)`
  for `POST /2010-04-01/Accounts/{AccountSid}/SIP/CredentialLists/{CredentialListSid}/Credentials/{Sid}/ProvisionCodes.json`.
  This VoiceML extension mints a single-use, 30-day device provisioning code.
  `domain:` is required and accepts either a bare label or a full
  `<label>.vml.voice.tel` name. The 201 response decodes as `SipProvisionCode`
  with `sid`, `code` and RFC 3339 `expires_at` readers. Use
  `client.with_idempotency_key(key)` to send the optional `Idempotency-Key`.

## [0.9.12] - 2026-12-21

Built against the canonical OpenAPI 0.9.12 contract (349 operations), including
Archived Calls deletion and Calls Day exports.

### Added
- `client.voice_v1.archived_calls.delete(date, sid)` for
  `DELETE /v1/Archives/{Date}/Calls/{Sid}`. Deletes only the archived Bulk
  Export record; the live Voice API call remains untouched. Unknown calls and
  repeated deletion are idempotent 204 responses, and the SDK returns `nil`.
- `client.voice_v1.export_days.list` and `client.voice_v1.export_days.fetch(day)`
  for Calls Day JSON-lines exports. `fetch` follows the presigned download
  redirect and returns the downloaded content.

## [0.9.11] - 2026-12-21

Built against the canonical OpenAPI 0.9.11 contract (346 operations), including
the 0.9.10 Message Feedback contract update.

### Added
- `time_limit:` on `calls.update` (`TimeLimit`): re-arms the call's maximum
  duration from answer; `-1` removes the cap.
- `byoc:` on `conferences.create_participant` (`Byoc`): BYOC trunk SID used
  when `to:` is a telephone number.

### Changed
- `messages.create_feedback` requires the `outcome:` keyword (`confirmed` or
  `unconfirmed`); Message Feedback create answers 200, and missing/invalid
  outcomes or an unknown message return 400 errors matching Twilio.

## [0.9.9] - 2026-12-20

Built against the canonical OpenAPI 0.9.9 contract (346 operations).

### Added
- `trim:` on `calls.start_recording` (`Trim`): `do-not-trim` is the REST
  default and leaves the recording untouched; `trim-silence` trims leading
  and trailing silence from the finished recording.

## [0.9.8] - 2026-12-20

Built against the canonical OpenAPI 0.9.8 contract (346 operations).

### Breaking changes
- **Ruby 3.1 and 3.2 are no longer supported**; the gem requires Ruby 3.3 or
  later. Both versions are past end of life, and the test toolchain's
  Addressable 2.10 prints a deprecation notice on them.

### Added
- `conferences.update(conference_sid, status:, announce_url:, announce_method:)`
  with every field optional; `end_conference` now delegates to it and passes
  `announce_url:` / `announce_method:` through.
- Conferences `update_participant`: `hold_url`, `hold_method`,
  `announce_url`, `announce_method`, `beep_on_exit`, `end_conference_on_exit`.
- Conferences `create_participant`: `beep`, `wait_url`, `wait_method`,
  `max_participants`, `record`, `recording_channels`, `recording_track`,
  `recording_status_callback`, `recording_status_callback_method`, `trim`,
  `conference_record`, `conference_trim`,
  `conference_recording_status_callback`,
  `conference_recording_status_callback_method`,
  `conference_recording_status_callback_event`, `machine_detection`,
  `machine_detection_timeout`, `machine_detection_speech_threshold`,
  `machine_detection_speech_end_threshold`,
  `machine_detection_silence_timeout`, `amd_status_callback`,
  `amd_status_callback_method`.
- `page:` and `page_token:` on the Monitor Alerts, Voice v1 (IpRecords,
  SourceIpMappings, ByocTrunks, ConnectionPolicies and their Targets),
  Conversations v1 and Pricing v1/v2 country lists.
- `requested_channels:` on `recordings.get_audio` (`RequestedChannels`).
- `retention_backup_enabled:` on `accounts.update` (VoiceML extension).
- `advanced_opt_out:` on Messaging Service create/update and the shared
  `/v1/Services` create (VoiceML extension).
- `voice_caller_id_lookup:` on IncomingPhoneNumbers create and update.
- `Application#public_application_connect_enabled` and
  `IncomingPhoneNumber#subresource_uris` readers.
- `Client#with_idempotency_key(key) { |client| ... }`: sends the optional
  `Idempotency-Key` header on every `/2010-04-01` POST that declares it.

### Changed
- IncomingPhoneNumbers `create_local` / `create_mobile` / `create_toll_free`
  accept the full create body (SMS, fallback, application, status callback
  and caller-ID lookup fields), not only `PhoneNumber`, `VoiceUrl` and
  `VoiceMethod`.
- `PricingPhoneNumberCountry#phone_number_prices` is `nil` when the API
  answers `null` (an ISO country with no pricing data), instead of `[]`.
- Development dependencies (rake, rspec, webmock, and the new rubocop) moved
  from the gemspec to the Gemfile; `Gemfile.lock` is now committed. The gem
  itself still has no runtime dependencies.

## [0.9.5] - 2026-10-21

### Added
- `time_limit` on Calls create (`TimeLimit`): maximum call duration in
  seconds — the server rejects an explicit 0 or a value over 14400; a
  negative value disables the limit.
- `conference_status_callback` / `conference_status_callback_method` /
  `conference_status_callback_event` on Conferences create_participant:
  conference-level state webhooks, alongside the existing per-leg
  `status_callback*` set.
- `pause_behavior` on Conferences update_recording (`PauseBehavior`),
  mirroring the call-scoped recording update; the method now takes
  explicit `status:` / `pause_behavior:` kwargs.
- `sms_url` / `sms_method` / `sms_fallback_url` / `sms_fallback_method`
  and `public_application_connect_enabled` on Applications create and
  update.
- `send_at` and `schedule_type` on Messages create for scheduled sends:
  `send_at` accepts a `Time`/`DateTime` (serialised ISO 8601 UTC) or an
  ISO 8601 string; `schedule_type` is `"fixed"` (the only value today).
- `speech_model`, `enable_automatic_punctuation` and
  `intelligence_service` on Calls start_transcription.

### Changed
- Calls start_transcription: `status_callback` renamed to
  `status_callback_url` (wire `StatusCallback` → `StatusCallbackUrl`); the
  old wire name was never read by the server. `status_callback_method`
  and `status_callback_events` are unchanged.

## [0.9.4] - 2026-10-21

### Added
- `voice_application_sid` / `status_callback` / `status_callback_method`
  on IncomingPhoneNumbers create and update: bind the number to an
  Application whose voice config wins over the number's own Voice*
  fields, and set the number-level lifecycle webhook for inbound calls.
- `call_delay` / `extension` / `status_callback` /
  `status_callback_method` on OutgoingCallerIds create: verification-call
  parameters (seconds to wait before placing the call, DTMF extension
  dialed after connect, and the webhook that fires with the verification
  outcome).

## [0.9.3] - 2026-10-18

### Breaking changes
- **Removed methods** for endpoints the API no longer serves (405 / error
  20004): `calls.list_streams`, `calls.get_stream`, `calls.list_siprec`,
  `calls.get_siprec`, `calls.list_transcriptions`,
  `calls.get_transcription`, and their `StreamList` / `SiprecList` /
  `TranscriptionList` models. The `start_*` / `stop_*` POST methods remain.
- **Pagination**: `each` iterators and `paginate` now follow
  `next_page_uri` (with its `PageToken`) verbatim instead of synthesising
  `Page=N`. Page-counting loops never terminated against the current API
  for Calls and Conferences, and Messages/Recordings rejected `Page>0`
  without a token. `total` and `num_pages` were removed from list
  envelopes; `start`, `end`, `first_page_uri` and `previous_page_uri`
  were added.
- **Retry policy**: non-idempotent requests (`POST`, `PATCH`) are no
  longer retried on 5xx responses or read timeouts, which could place
  duplicate calls or send duplicate messages. They are retried only on
  429 and on connection-establishment failures where the request was
  provably not sent. `GET`/`HEAD`/`PUT`/`DELETE` keep the previous
  behaviour.
- **Removed non-spec parameters**: `calls.list` no longer accepts
  `start_time_gte` / `start_time_lte` (`StartTime>=` / `StartTime<=` were
  never spec parameters); the API's documented filters are
  `start_time` / `start_time_lt` / `start_time_gt`.
- **Unknown kwargs are rejected**: resource methods now raise
  `ArgumentError` for keyword arguments outside the endpoint's parameter
  set instead of silently dropping them.
- **IncomingPhoneNumbers**: `create` / `update` no longer send
  `FriendlyName` (not settable per spec); `create_local` /
  `create_mobile` / `create_toll_free` accept only `PhoneNumber`,
  `VoiceUrl` and `VoiceMethod`.
- **Ruby floor** raised from 3.0 to 3.1 (3.0 is EOL and untested).

### Added
- 36 operations previously missing: Accounts fetch/update, Balance,
  OutgoingCallerIds (list/create/fetch/update/delete), Message Media
  (list/fetch/delete), Exports (list/download), account Transcriptions
  (list/fetch/delete), recording Transcriptions (list/fetch/delete),
  conference recording create, Usage Records (list plus the AllTime,
  Daily, LastMonth, Monthly, ThisMonth, Today, Yearly and Yesterday
  windows), SIP Registrations list, Messaging Service sender phone
  numbers (list/create/fetch/delete), and `openapi_yaml` / `openapi_yml`
  diagnostics.
- Monitor v1 Alerts: `client.monitor_alerts.list` (severity and
  date-window filters) and `.fetch`, with `each` / `next_page` over the
  `/v1` `meta` envelope.
- `messages.create_feedback(sid, outcome:)` — delivery-quality feedback
  for a Message.
- `accounts.rotate_key` — rotates the account's API key; the new key is
  returned on `VoiceML::AccountWithKey#api_key` and excluded from
  `inspect` / `to_s`.
- `VoiceML::RequestValidator` and `VoiceML.validate_request` for
  verifying `X-Twilio-Signature` webhook signatures (constant-time
  compare, default-port normalisation), plus `#signature` for computing
  them in tests.
- MMS support on `messages.create` (`media_url` repeated keys, `body`
  now optional when media is present), `ValidityPeriod` and
  `StatusCallbackMethod`.
- `sms_url` / `sms_method` / `sms_fallback_url` / `sms_fallback_method`
  / `sms_application_sid` on IncomingPhoneNumbers create and update;
  `friendly_name` / `beta` / `origin` list filters.
- `message_status_callback` / `sms_status_callback` on Applications;
  `recording_track` on recording create and `pause_behavior` on update;
  `friendly_name` filters on the SIP lists.
- `Client#next_page` / `paginate` helpers; `/v1` lists follow
  `meta.next_page_url` on the configured product host only.
- Typed `Notification` and `CallEvent` models; new response fields
  (`Recording#track`, `MessagingService#advanced_opt_out`,
  IncomingPhoneNumber `sms_*` / `subresource_uris` / `status` / `origin`
  / `emergency_*`, Application `sms_*`).

### Fixed
- **Thread safety**: a shared `Net::HTTP` connection previously served
  concurrent requests while the mutex covered only connection lookup,
  handing threads one another's responses. The whole exchange is now
  serialised per origin, one connection is kept per origin, and injected
  `http_client:` objects are never finished by the SDK.
- `Retry-After` is honoured as delta-seconds or an HTTP-date, capped at
  60 seconds; beyond the cap the rate-limit error is raised immediately
  with `retry_after` set.
- Every caller-supplied path segment is percent-encoded (`+` as `%2B`,
  space as `%20`); `?` can no longer inject a query or `../` traverse
  paths.
- Recording-audio redirects drop the Authorization header when the host
  or scheme changes and refuse https-to-http downgrades.
- `Time` values serialise as UTC ISO-8601 (previously Ruby's
  `"2026-10-17 12:00:00 UTC"` `to_s` form); `Hash` values serialise as
  JSON.
- Boolean `false` no longer decodes as `nil` in Messaging/SIP/Voice
  v1/Conversations/Pricing/Routes models.
- Network failures (`Errno::ETIMEDOUT`, `OpenSSL::SSL::SSLError`,
  `Net::WriteTimeout`, `Errno::ENETUNREACH`, URI errors) now surface as
  `VoiceML::ConnectionError` subclasses instead of leaking through
  `rescue VoiceML::Error`.
- The API key never appears in `inspect` / `to_s` output of the client,
  transport or resources.
- Diagnostics (`/health`, `/openapi*`) route through the transport (no
  credentials required or sent) and raise `ServerError` on 503 instead
  of a raw error; `health` treats `warnings` as optional.
- 2xx decode failures report "could not decode" with the cause attached
  instead of "non-JSON success response".

### Security
- Retry defaults no longer replay non-idempotent requests after
  timeouts or 5xx responses (duplicate call/SMS prevention).
- Credentials are excluded from default object inspections.

### Docs
- README rewritten against the current API: correct operation counts,
  working examples, honest credential wording (VoiceML issues its own
  credentials; Twilio-issued credentials do not work here), current
  pagination and retry descriptions, and fictional `555-0100`-range
  example numbers throughout.
- SECURITY.md supported-versions table updated to 0.9.x.
