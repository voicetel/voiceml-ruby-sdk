# frozen_string_literal: true

require 'date'
require 'json'
require 'net/http'
require 'openssl'
require 'time'
require 'uri'

require_relative 'errors'
require_relative 'version'

module VoiceML
  # HTTP transport with exclusive connection use, per-host keep-alive, and
  # method-aware retries. Caller-supplied connections remain caller-owned.
  # @api private
  class Transport
    DEFAULT_BASE_URL = 'https://voiceml.voicetel.com'
    DEFAULT_TIMEOUT = 30
    DEFAULT_MAX_RETRIES = 2
    RETRYABLE_STATUSES = [429, 500, 502, 503, 504].freeze
    IDEMPOTENT_METHODS = %w[GET HEAD DELETE PUT].freeze
    RETRY_AFTER_CAP = 60.0
    MAX_REDIRECTS = 5
    IDEMPOTENCY_HEADER = 'Idempotency-Key'
    # POSTs under the 2010-04-01 account tree declare the optional
    # Idempotency-Key header, except the SIP Domain recording update and
    # MessageWaiting count update.
    IDEMPOTENT_POST_PATH = %r{\A/2010-04-01/Accounts/[^/]+(?:/|\.json\z)}
    NO_IDEMPOTENCY_PATH = %r{/SIP/Domains/[^/]+/(?:Recording|MessageWaiting/[^/]+)\.json\z}

    # Carries the phase separately from the exception type: an SSL error or
    # ETIMEDOUT during a response is not proof that a POST was never sent.
    class NetworkFailure < StandardError
      attr_reader :original, :connecting

      def initialize(original, connecting)
        super(original.message)
        @original = original
        @connecting = connecting
      end
    end
    private_constant :NetworkFailure

    def self.strip_trailing_slashes(value)
      i = value.length
      i -= 1 while i.positive? && value.getbyte(i - 1) == 47
      value[0, i]
    end

    attr_reader :account_sid, :base_url, :max_retries, :timeout, :user_agent

    # `http_client:` is a Net::HTTP for one origin, or a factory
    # `->(host, port) { Net::HTTP.new(host, port) }` for multiple origins.
    # A one-argument factory receiving a URI is also accepted.
    def initialize(account_sid: nil, api_key: nil, base_url: DEFAULT_BASE_URL,
                   timeout: DEFAULT_TIMEOUT, max_retries: DEFAULT_MAX_RETRIES,
                   user_agent: nil, http_client: nil)
      validate_credentials(account_sid, api_key)
      validate_options(timeout, max_retries, http_client)

      @account_sid = account_sid
      @credential = -> { api_key }
      @base_url = validated_base_url(base_url)
      @timeout = timeout
      @max_retries = max_retries
      @user_agent = user_agent || "voiceml-ruby/#{VoiceML::VERSION}"
      @http_client = http_client
      @connections = {}
      @mutex = Mutex.new
      @idempotency_slot = :"voiceml_idempotency_key_#{object_id}"
    end

    # Send `key` as the `Idempotency-Key` header on every POST the block makes
    # to an operation that declares it. The key is fiber-local and scoped to
    # this transport, so concurrent threads and other clients are unaffected.
    # Nested calls restore the outer key when the inner block returns.
    def with_idempotency_key(key)
      raise ArgumentError, 'with_idempotency_key requires a block' unless block_given?
      unless key.is_a?(String) && !key.empty? && !key.match?(/[\r\n]/)
        raise ArgumentError, 'idempotency key must be a non-empty single-line String'
      end

      previous = Thread.current[@idempotency_slot]
      Thread.current[@idempotency_slot] = key
      begin
        yield
      ensure
        Thread.current[@idempotency_slot] = previous
      end
    end

    # Release SDK-owned sockets. In-flight requests finish before close runs;
    # caller-owned clients are retained and never finished by this method.
    def close
      @mutex.synchronize do
        @connections.delete_if do |_origin, (http, owned)|
          finish(http) if owned
          owned
        end
      end
    end

    def request(method, path, params: nil, form: nil, json: nil, base_url: nil, auth: true)
      uri = build_uri(path, base_url, params)
      parse_response(send_with_retries(method, uri, form: form, json: json, auth: auth))
    end

    # Raw text and JSON use the same client, timeout, auth and retry policy.
    def request_raw(method, path, params: nil, base_url: nil, auth: true)
      uri = build_uri(path, base_url, params)
      response = send_with_retries(method, uri, auth: auth, accept: '*/*')
      raise_for_response(response) unless response.is_a?(Net::HTTPSuccess)

      [response.code.to_i, response.body.to_s, response.each_header.to_h]
    end

    # Authenticated binary GET with manual, origin-aware redirect handling.
    def fetch_bytes(path, base_url: nil, params: nil)
      origin = build_uri(path, base_url, params)
      uri = origin
      redirects = 0
      loop do
        response = send_with_retries(:get, uri, auth: same_origin?(origin, uri), accept: '*/*')
        unless response.is_a?(Net::HTTPRedirection)
          raise_for_response(response) unless response.is_a?(Net::HTTPSuccess)

          return [response.code.to_i, response.body.to_s, response.each_header.to_h]
        end
        raise ConnectionError.new('too many redirects', status_code: 0) if redirects >= MAX_REDIRECTS

        target = resolve_redirect(uri, response['location'])
        if uri.scheme == 'https' && target.scheme == 'http'
          raise ConnectionError.new('refusing an https -> http redirect', status_code: 0)
        end

        uri = target
        redirects += 1
      end
    end

    def inspect
      "#<#{self.class.name} account_sid=#{@account_sid} base_url=#{@base_url}>"
    end
    alias to_s inspect

    private

    def build_uri(path, override, params)
      base = override || @base_url
      uri = URI.parse(path)
      uri = URI.join("#{base}/", path) unless uri.absolute?
      unless uri.is_a?(URI::HTTP) && uri.host && !uri.userinfo
        raise ArgumentError, 'expected an HTTP(S) request URL without userinfo'
      end

      uri.query = encode_values(params) if params && !params.empty?
      uri
    rescue URI::Error, ArgumentError, TypeError => e
      raise ConnectionError.new("invalid request URI: #{e.message}", status_code: 0)
    end

    # These failures can only occur while establishing the connection (DNS,
    # routing, TCP connect, TLS handshake), so the request was provably never
    # sent — safe to retry even for POST.
    CONNECT_PHASE_ERRORS = [SocketError, Net::OpenTimeout, OpenSSL::SSL::SSLError,
                            Errno::ECONNREFUSED, Errno::ETIMEDOUT,
                            Errno::ENETUNREACH, Errno::EHOSTUNREACH].freeze
    private_constant :CONNECT_PHASE_ERRORS

    def send_with_retries(method, uri, form: nil, json: nil, auth: true, accept: 'application/json')
      verb = method.to_s.upcase
      idempotent = IDEMPOTENT_METHODS.include?(verb)
      attempt = 0
      loop do
        response = exchange(uri, build_request(verb, uri, form: form, json: json, auth: auth, accept: accept))
        delay = retry_delay(response, attempt, idempotent)
        return response if delay.nil?

        sleep_for(delay) if delay.positive?
        attempt += 1
      rescue NetworkFailure => e
        safe_connect = CONNECT_PHASE_ERRORS.any? { |c| e.original.is_a?(c) }
        if attempt < @max_retries && (idempotent || safe_connect)
          sleep_for(backoff_delay(attempt))
          attempt += 1
          next
        end
        raise ConnectionError.new("transport error after #{attempt + 1} attempt(s): #{e.original.message}",
                                  status_code: 0), cause: e.original
      end
    end

    # The seconds to wait before retrying `response`, or nil to return it.
    # A 429 whose Retry-After exceeds RETRY_AFTER_CAP raises at once.
    def retry_delay(response, attempt, idempotent)
      status = response.code.to_i
      retry_after = retry_after_seconds(response)
      raise_for_response(response) if status == 429 && retry_after && retry_after > RETRY_AFTER_CAP
      return nil unless attempt < @max_retries && (status == 429 || (idempotent && RETRYABLE_STATUSES.include?(status)))

      response.body # Net::HTTP buffers the complete body before releasing the connection.
      retry_after || backoff_delay(attempt)
    end

    def build_request(verb, uri, form:, json:, auth:, accept:)
      req = build_net_request(verb, uri)
      req['Accept'] = accept
      req['User-Agent'] = @user_agent
      idempotency_key = idempotency_key_for(verb, uri)
      req[IDEMPOTENCY_HEADER] = idempotency_key if idempotency_key
      authenticate(req) if auth
      write_body(req, form: form, json: json)
      req
    end

    def authenticate(req)
      key = @credential.call
      unless @account_sid && key
        raise ConfigurationError,
              'account_sid and api_key are required for authenticated requests'
      end

      req.basic_auth(@account_sid, key)
    end

    def write_body(req, form:, json:)
      if json
        req['Content-Type'] = 'application/json'
        req.body = JSON.generate(json)
      elsif form
        req['Content-Type'] = 'application/x-www-form-urlencoded'
        req.body = encode_values(form)
      end
    end

    def validate_credentials(account_sid, api_key)
      if !account_sid.nil? && (!account_sid.is_a?(String) || account_sid.empty?)
        raise ConfigurationError, 'account_sid must not be empty'
      end
      return unless !api_key.nil? && (!api_key.is_a?(String) || api_key.empty?)

      raise ConfigurationError, 'api_key must not be empty'
    end

    def validate_options(timeout, max_retries, http_client)
      unless max_retries.is_a?(Integer) && max_retries >= 0
        raise ConfigurationError,
              'max_retries must be an integer >= 0'
      end
      unless timeout.is_a?(Numeric) && timeout.positive? && timeout.finite?
        raise ConfigurationError, 'timeout must be positive and finite'
      end
      return if http_client.nil? || http_client.is_a?(Net::HTTP) || http_client.respond_to?(:call)

      raise ConfigurationError, 'http_client must be a Net::HTTP or a callable'
    end

    def validated_base_url(base_url)
      uri = URI.parse(base_url)
      unless uri.is_a?(URI::HTTP) && uri.host && !uri.userinfo && !uri.query && !uri.fragment
        raise ArgumentError, 'expected an HTTP(S) base URL without credentials, query, or fragment'
      end

      self.class.strip_trailing_slashes(base_url)
    rescue URI::Error, ArgumentError, TypeError => e
      raise ConfigurationError, "invalid base_url: #{e.message}"
    end

    # The lock covers both connection selection and the entire response read.
    # Host changes do not finish connections belonging to another origin.
    def exchange(uri, req)
      @mutex.synchronize do
        origin = [uri.scheme, uri.host, uri.port]
        connecting = true
        http, owned = @connections[origin] ||= connection_for(uri)
        http.max_retries = 0 # Only the counted SDK retry loop may resend a request.
        http.start unless http.started?
        connecting = false
        http.request(req)
      rescue Error
        raise
      rescue StandardError => e
        @connections.delete(origin)
        finish(http) if http && owned
        raise NetworkFailure.new(e, connecting), cause: e
      end
    end

    def connection_for(uri)
      owned = @http_client.nil?
      http = if owned
               Net::HTTP.new(uri.host, uri.port)
             elsif @http_client.is_a?(Net::HTTP)
               @http_client
             elsif single_argument_factory?
               @http_client.call(uri)
             else
               @http_client.call(uri.host, uri.port)
             end
      unless http.is_a?(Net::HTTP) && http.address == uri.host && http.port == uri.port
        raise ConfigurationError, 'http_client must match the requested host/port; use a factory for multiple hosts'
      end

      if !http.started?
        http.use_ssl = uri.scheme == 'https'
      elsif http.use_ssl? != (uri.scheme == 'https')
        raise ConfigurationError, 'http_client TLS scheme does not match the requested origin'
      end
      if owned
        http.open_timeout = @timeout
        http.read_timeout = @timeout
        http.write_timeout = @timeout
        http.keep_alive_timeout = 30
      end
      [http, owned]
    end

    # A factory taking the request URI, rather than (host, port).
    def single_argument_factory?
      @http_client.method(:call).arity == 1 || (@http_client.respond_to?(:arity) && @http_client.arity == 1)
    end

    def finish(http)
      http.finish if http.started?
    rescue IOError, SystemCallError
      nil # A closed socket already satisfies close's postcondition.
    end

    def idempotency_key_for(verb, uri)
      return nil unless verb == 'POST'

      key = Thread.current[@idempotency_slot]
      return nil if key.nil?
      return nil unless uri.path.match?(IDEMPOTENT_POST_PATH) && !uri.path.match?(NO_IDEMPOTENCY_PATH)

      key
    end

    def build_net_request(verb, uri)
      klass = { 'GET' => Net::HTTP::Get, 'HEAD' => Net::HTTP::Head, 'POST' => Net::HTTP::Post,
                'PUT' => Net::HTTP::Put, 'PATCH' => Net::HTTP::Patch, 'DELETE' => Net::HTTP::Delete }[verb]
      raise ArgumentError, "unsupported HTTP method: #{verb}" unless klass

      klass.new(uri)
    end

    def encode_values(values)
      pairs = []
      values.each do |key, value|
        next if value.nil?

        (value.is_a?(Array) ? value : [value]).each { |v| pairs << [key.to_s, format_scalar(v)] }
      end
      URI.encode_www_form(pairs)
    end

    def format_scalar(value)
      case value
      when Time then value.getutc.iso8601
      when DateTime then value.new_offset(0).iso8601
      when Date then value.iso8601
      when Hash then JSON.generate(value)
      else value.to_s
      end
    end

    def retry_after_seconds(response)
      text = response['retry-after']
      return nil unless text
      return text.to_f if text.match?(/\A\d+(?:\.\d+)?\z/)

      [Time.httpdate(text) - Time.now, 0.0].max
    rescue ArgumentError
      nil
    end

    def backoff_delay(attempt)
      rand * [8.0, 0.5 * (2**[attempt, 5].min)].min
    end

    def sleep_for(seconds)
      sleep(seconds)
    end

    def resolve_redirect(uri, location)
      raise ArgumentError, 'redirect missing Location' if location.nil? || location.empty?

      target = URI.join(uri.to_s, location)
      unless target.is_a?(URI::HTTP) && target.host && !target.userinfo
        raise ArgumentError,
              'redirect must use HTTP(S) without userinfo'
      end

      target
    rescue URI::Error, ArgumentError => e
      raise ConnectionError.new("invalid redirect: #{e.message}", status_code: 0)
    end

    def same_origin?(left, right)
      left.scheme == right.scheme && left.host == right.host && left.port == right.port
    end

    def parse_response(response)
      raise_for_response(response) unless response.is_a?(Net::HTTPSuccess)
      return nil if response.body.nil? || response.body.empty?

      JSON.parse(response.body)
    rescue JSON::ParserError => e
      raise ApiError.new("could not decode success response as JSON: #{e.message}",
                         status_code: response.code.to_i, body: response.body)
    end

    def raise_for_response(response)
      raw = response.body
      body = begin
        raw.nil? || raw.empty? ? raw : JSON.parse(raw)
      rescue JSON::ParserError
        raw
      end
      data = body.is_a?(Hash) ? body : {}
      code = data['code']
      code = code.to_i if code.is_a?(String) && code.match?(/\A\d+\z/)
      error = VoiceML.error_from_response(response.code.to_i, data['message'] || "HTTP #{response.code}",
                                          code: code, body: body, more_info: data['more_info'])
      error.retry_after = retry_after_seconds(response) if error.is_a?(RateLimitError)
      raise error
    end
  end

  # A redacting transport view pinned to one product origin.
  # @api private
  class ScopedTransport
    attr_reader :base_url

    def initialize(inner, base_url)
      @inner = inner
      @base_url = Transport.strip_trailing_slashes(base_url)
    end

    def account_sid
      @inner.account_sid
    end

    def request(method, path, **)
      @inner.request(method, path, **, base_url: @base_url)
    end

    def request_raw(method, path, **)
      @inner.request_raw(method, path, **, base_url: @base_url)
    end

    def fetch_bytes(path, params: nil)
      @inner.fetch_bytes(path, base_url: @base_url, params: params)
    end

    def inspect
      "#<#{self.class.name} base_url=#{@base_url}>"
    end
    alias to_s inspect
  end
end
