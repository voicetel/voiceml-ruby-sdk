# 📞 VoiceML Ruby SDK

The official Ruby client for the [VoiceML REST API](https://voicetel.com/docs/api/v0.9/voiceml/) — Twilio-compatible outbound voice and answering-machine-detection from VoiceTel, with idiomatic snake_case kwargs, structured errors, and a Twilio-compatible wire format.

![Version](https://img.shields.io/badge/version-0.9.25-blue)
![Ruby](https://img.shields.io/badge/ruby-3.3%2B-red)
![License](https://img.shields.io/badge/license-MIT-green)
![Tests](https://img.shields.io/badge/tests-346%20examples-brightgreen)
![Gem](https://img.shields.io/badge/gem-voiceml-blue)

## 📚 Table of Contents

- [Features](#-features)
- [Installation](#-installation)
- [Quickstart](#-quickstart)
- [Authentication](#-authentication)
- [Resource Reference](#-resource-reference)
- [Error Handling](#-error-handling)
- [Pagination](#-pagination)
- [Migration from twilio-ruby](#-migration-from-twilio-ruby)
- [Rate Limits](#-rate-limits)
- [Idempotency keys](#-idempotency-keys)
- [Development](#-development)
- [API Documentation](#-api-documentation)
- [Contributors](#-contributors)
- [Sponsors](#-sponsors)
- [License](#-license)

## ✨ Features

### 🧱 Idiomatic Ruby End-to-End
- **snake_case kwargs everywhere** — `to:`, `from:`, `machine_detection:`, `status_callback:` — automatically translated to Twilio's PascalCase wire field names internally.
- **Resource-style API** — `client.calls.create(...)`, `client.queues.list`, `client.messages.each` — flat, predictable, no `account(sid).calls.create(...)` chain.
- **Twilio-compatible wire shapes** — `AccountSid`, `From`, `To`, status callbacks, pagination envelopes — match what Twilio's Programmable Voice API documents, so existing Twilio client patterns map directly.

### 🔁 Production-Grade Transport
- **Automatic retry** with exponential backoff on 429 / 5xx and transport errors — honors `Retry-After` headers.
- **Optional `Idempotency-Key`** on the POSTs that accept it — see [Idempotency keys](#-idempotency-keys).
- **Configurable timeouts** per client.
- **HTTP Basic auth** with `AccountSid:ApiKey` — exactly what the Twilio Ruby SDK uses, so existing credentials work unchanged. Accepts the `auth_token:` keyword as an alias for migration-compatible drop-in.
- **Structured exception hierarchy** — `RateLimitError`, `AuthenticationError`, `NotFoundError`, etc. all subclasses of `VoiceML::ApiError` you can rescue broadly or narrowly.

### 📞 API Resources
- **Calls** — originate, fetch, terminate, update + per-call recordings, streams, siprec, transcriptions, notifications, events, and the `/Calls/{sid}/Payments` lifecycle (Pay TwiML companion).
- **Conferences** — list, fetch, update (announce, end), plus participants (create with recording and answering-machine detection; mute / hold / announce / kick) and conference-scoped recordings.
- **Queues** — create, list, update, delete, peek, dequeue (front or specific member).
- **Applications** — CRUD on stored TwiML + callback bundles.
- **Recordings** — account-wide list, metadata fetch, audio fetch (follows S3 redirect), delete.
- **Messages** — create, fetch, list (To/From/DateSent filters + pagination), update (Body redaction; Status=canceled), delete, delivery feedback (`create_feedback`).
- **IncomingPhoneNumbers** — list, fetch, update.
- **Notifications** — fetch, list.
- **Monitor Alerts** — `client.monitor_alerts` list (severity + date-window filters) and fetch over the `/v1` `meta` envelope.
- **Accounts** — `client.accounts.fetch` / `update` / `fetch_balance` / `rotate_key` (key rotation returns the new key on `AccountWithKey#api_key`).
- **SIP** — SIP Trunking: Domains (CRUD, recording policy and message-waiting counts), CredentialLists + Credentials (CRUD) and provisioning codes (mint/revoke), IpAccessControlLists + IpAddresses (CRUD), Domain↔ACL/CredentialList mappings (historical, Auth/Calls, Auth/Registrations namespaces).
- **Routes V2** — Twilio Inbound Processing Region API: `client.routes_v2.sip_domains.fetch(name)` / `update(name, voice_region:, friendly_name:)`.
- **Voice v2 Recording Configurations** — `client.voice_v2_recording_configurations` CRUD (`create`, `fetch`, `list(page_size:, page_token:)`, `update`, `delete`) on `/v2/Configurations/Recording` with JSON bodies and `content`/`meta` list envelope.
- **Messaging Service** — `client.messaging_v1.services` CRUD (`MG...` services), routed automatically at the `messaging.voicetel.com` product host.
- **Pricing** — read-only `client.pricing.v1` / `client.pricing.v2` for Voice, Messaging, PhoneNumbers, and Trunking country + number lookups.
- **Diagnostics** — `/health` deep probe, OpenAPI spec.

### 🌐 Per-product hosts
VoiceML mirrors Twilio's product-per-subdomain model. The whole `conversations_v1` group is routed to `conversations.voicetel.com` and `messaging_v1` to `messaging.voicetel.com`, while everything else stays on the default `voiceml.voicetel.com`. These hosts are derived automatically from `base_url`; a non-`voicetel.com` base (e.g. a self-hosted instance) keeps every product on that single host. Override per product with `messaging_base_url:` / `conversations_base_url:` on the client constructor.

### 🧪 Tested
- **Verified source snapshot:** at OpenAPI 0.9.25 source snapshot, **346 examples** complete with **0 failures** and one expected pending example when the optional external corpus is absent (**574 examples** with the corpus supplied). Mocked HTTP (`webmock`) coverage includes **364/364 SDK-backed contract operations** against the vendored OpenAPI 0.9.25 document (207 paths and 366 canonical operations; `meetingProvider.fetch` and `rtcTurnProvider.fetch` remain source-only). The optional offline conformance corpus contains **229 fixtures** (224 successful responses plus 5 error responses). The five error fixtures are not complete error coverage, and these offline results do not establish live API behavior.
- Integration smoke spec gated by env vars — safe for CI.

### 📦 Clean Distribution
- Zero codegen footprint — every byte hand-written.
- Pure-Ruby, no native extensions.
- Ships via [RubyGems](https://rubygems.org/gems/voiceml).

## 🚀 Installation

```bash
gem install voiceml
```

Or in your `Gemfile`:

```ruby
gem 'voiceml', '~> 0.9.25'
```

Requires Ruby 3.3 or later.

## 🏁 Quickstart

```ruby
require 'voiceml'

client = VoiceML::Client.new(
  account_sid: 'AC00000000000000000000000000000001',
  api_key:     ENV.fetch('VOICEML_API_KEY')
)

call = client.calls.create(
  to:                '+14155550100',
  from:              '+14155550101',
  url:               'https://example.com/twiml',
  machine_detection: 'DetectMessageEnd'
)

puts call.sid, call.status

client.queues.list.queues.each do |q|
  puts "#{q.friendly_name}: #{q.current_size}"
end
```

## 🔑 Authentication

Every endpoint uses **HTTP Basic** with your `AccountSid` as the username and your per-tenant API key as the password — the same positions Twilio SDKs use, so existing credential-passing code migrates unchanged. VoiceML issues its own credentials; Twilio-issued credentials do not work here.

- **Username** = your `AccountSid` (Twilio-format `AC` + 32 hex chars).
- **Password** = your per-tenant API key (pass as `api_key:` or, for migration-compatible drop-in, `auth_token:`).

```ruby
client = VoiceML::Client.new(account_sid: 'AC...', api_key: '...')
client.diagnostics.health  # uses your AccountSid + key on every call
```

> Don't have credentials yet? See **[voicetel.com/docs/api/v0.9/voiceml/](https://voicetel.com/docs/api/v0.9/voiceml/)** for issuance and rotation.

## 🗺️ Resource Reference

| Resource | Methods | Covers |
|---|---|---|
| `client.calls` | originate, fetch, list, terminate, update | + per-call recordings, streams, siprec, transcriptions, notifications, events, payments |
| `client.conferences` | list, fetch, end | participants (mute / hold / kick), conference-scoped recordings |
| `client.queues` | create, list, update, delete | peek, dequeue (front or specific member) |
| `client.applications` | CRUD on TwiML + callback bundles | |
| `client.recordings` | account-wide list, metadata, audio fetch, delete | follows S3 redirect for audio |
| `client.messages` | create, fetch, list, update, delete, create_feedback | To/From/DateSent filters; Body redaction; Status=canceled; delivery feedback |
| `client.incoming_phone_numbers` | list, fetch, update | |
| `client.notifications` | fetch, list | |
| `client.monitor_alerts` | list, fetch | Monitor v1 Alerts (`/v1` `meta` envelope); severity + date-window filters |
| `client.voice_v1.archived_calls` | delete | `DELETE /v1/Archives/{Date}/Calls/{Sid}`; Bulk Export only, not the live call |
| `client.voice_v1.export_days` | list, fetch | Calls Day JSON-lines exports; fetch follows the presigned download redirect |
| `client.accounts` | fetch, update, fetch_balance, rotate_key | rotate_key returns the new API key on `AccountWithKey#api_key` |
| `client.messaging_v1.services` | create, list, fetch, update, delete | Messaging Service (`MG...`); routed at `messaging.voicetel.com` |
| `client.pricing.v1` / `.v2` | countries.list / fetch, numbers.fetch | Voice, Messaging, PhoneNumbers, Trunking (read-only, default host) |
| `client.diagnostics` | `/health`, OpenAPI spec | |

Methods accept idiomatic snake_case keyword arguments — they're translated to Twilio's PascalCase wire field names internally:

```ruby
client = VoiceML::Client.new(account_sid: 'AC...', api_key: '...')

call = client.calls.create(
  to:   '+14155550100',
  from: '+14155550101',
  url:  'https://example.com/twiml'
)

# On a live call, open a Pay session:
session = client.calls.start_payment(
  call.sid,
  idempotency_key: 'order-482917',
  status_callback: 'https://example.com/pay-status'
)
puts session.sid, session.status
```

## 🚨 Error Handling

All errors inherit from `VoiceML::Error`. The `VoiceML::ApiError` family carries the HTTP status, the Twilio-compatible error code, and the parsed response body. Rescue broadly or narrowly:

| Status | Exception |
|--------|-----------|
| 400 | `BadRequestError` |
| 401 | `AuthenticationError` |
| 403 | `PermissionDeniedError` |
| 404 | `NotFoundError` |
| 409 | `ConflictError` |
| 410 | `GoneError` |
| 429 | `RateLimitError` |
| 501 | `NotImplementedAPIError` |
| 5xx | `ServerError` |
| other | `ApiError` |

```ruby
begin
  client.calls.get('CA00000000000000000000000000000aaa')
rescue VoiceML::NotFoundError => e
  warn "That call isn't on your account: #{e.message}"
rescue VoiceML::RateLimitError => e
  warn "Slow down — status #{e.status_code}, code #{e.code}"
rescue VoiceML::ApiError => e
  warn "API error #{e.status_code}: #{e.message}"
end
```

The Twilio-compatible error body (`code`, `message`, `more_info`, `status`) is parsed onto `error.code` / `error.message` with the raw payload on `error.body`.

## 📄 Pagination

List operations return a typed response with a Twilio-compatible pagination envelope (`page`, `page_size`, `next_page_uri`, `previous_page_uri`, …). For `/Calls`, `/Conferences`, `/Queues`, `/Recordings`, and `/Messages`, use the `each` helper to walk every page transparently. Block form yields each item; without a block, returns an `Enumerator`:

```ruby
# Block form — yields each Call across all pages
client.calls.each(status: 'completed', page_size: 200) do |call|
  process(call)
end

# Enumerator form — chain with Enumerable methods
recent = client.messages.each(from: '+14155550101', page_size: 200).first(50)

client.queues.each do |q|
  archive(q) if q.current_size.zero?
end
```

For other resources, page manually with `client.<resource>.list(page: n, page_size: 100)`.

## 🔁 Migration from twilio-ruby

The `account_sid` + auth-token pair `Twilio::REST::Client.new` validates in its constructor works unchanged here. The SDK accepts `auth_token:` as a Twilio-compatible alias for `api_key:`:

```ruby
# Before — twilio-ruby
require 'twilio-ruby'
client = Twilio::REST::Client.new('AC...', '<token>')

# After — voiceml (Twilio-compatible)
require 'voiceml'
client = VoiceML::Client.new(account_sid: 'AC...', auth_token: '<api-key>')
```

Method names follow the resource map above (`client.calls.create(...)`, `client.queues.list`, …) rather than twilio-ruby's `client.api.v2010.accounts(sid).calls.create(...)` chain — flatter, fewer keystrokes, same wire format on the way out.

## ⏱️ Rate Limits

VoiceML applies per-tenant rate limits at the edge. The SDK automatically retries 429 responses with `Retry-After` honored, up to `max_retries` (default `2`). To bump it:

```ruby
client = VoiceML::Client.new(
  account_sid: 'AC...',
  api_key:     '...',
  max_retries: 4,
  timeout:     60
)
```

## 🔑 Idempotency keys

Every `/2010-04-01` POST that declares the optional `Idempotency-Key` header
carries it inside `with_idempotency_key`:

```ruby
require 'securerandom'

call = client.with_idempotency_key(SecureRandom.uuid) do |c|
  c.calls.create(to: '+14155550100', from: '+14155550101', url: 'https://example.com/handler')
end
```

After a completed request returns a 2xx, 3xx or 4xx, the server can replay that
response for up to 24 hours to a request with the same key and identical body.
Reusing a key with a different body raises `VoiceML::ConflictError` (409, code
20040). Use one key per logical operation. The key is local to the calling
thread and to the client, and it does not change the retry policy: POSTs are
still not retried on 5xx.

## 🛠️ Development

```bash
git clone https://github.com/voicetel/voiceml-ruby-sdk
cd voiceml-ruby-sdk
bundle install

# Run the full spec suite (fast, no network)
bundle exec rspec

# Run a single file
bundle exec rspec spec/pagination_spec.rb

# Lint (CI enforces zero offenses)
bundle exec rubocop

# Zero Ruby warnings
RUBYOPT=-w bundle exec rspec

# Build the gem
gem build voiceml.gemspec
```

## 📖 API Documentation

- **Reference docs:** [voicetel.com/docs/api/v0.9/voiceml/](https://voicetel.com/docs/api/v0.9/voiceml/)
- **Validator:** [voicetel.com/voiceml/validator/](https://voicetel.com/voiceml/validator/)
- **SDK catalogue:** [voicetel.com/docs/voiceml-sdks/](https://voicetel.com/docs/voiceml-sdks/)
- **YARD comments:** every resource method carries `@param` / `@return` docs — `yard doc lib` builds them locally.

## 🙌 Contributors

- [Michael Mavroudis](https://github.com/mavroudis) — Lead Developer

Contributions welcome. Open an issue describing the change you want to make, or send a pull request against `main`.

## 💖 Sponsors

| Sponsor | Contribution |
|---------|--------------|
| [VoiceTel Communications](https://voicetel.com) | Primary development and production hosting |

## 📄 License

MIT. See [LICENSE](LICENSE) and [voicetel.com/legal/](https://voicetel.com/legal/).
