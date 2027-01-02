# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

# The few ElevenLabs calls the recorders make. The key comes from the
# environment, never from a file in the repo:
#
#   export ELEVENLABS_API_KEY=...
module ElevenLabs
  API = 'https://api.elevenlabs.io'

  module_function

  def key!
    key = ENV.fetch('ELEVENLABS_API_KEY', '').strip
    key.empty? ? abort('Set ELEVENLABS_API_KEY first.') : key
  end

  # A JSON request, retried with backoff when rate-limited or when
  # ElevenLabs has a bad moment. Raises with ElevenLabs' own message otherwise.
  def request(method, path, body: nil, query: {})
    uri = URI("#{API}#{path}")
    uri.query = URI.encode_www_form(query) unless query.empty?
    req = (method == :post ? Net::HTTP::Post : Net::HTTP::Get).new(uri)
    req['xi-api-key'] = key!
    req['Content-Type'] = 'application/json'
    req.body = JSON.generate(body) if body
    attempts = 0
    loop do
      res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 300) { |h| h.request(req) }
      return res if res.is_a?(Net::HTTPSuccess)

      attempts += 1
      if (res.code == '429' || res.code.start_with?('5')) && attempts < 5
        sleep(2**attempts)
        next
      end
      detail = (JSON.parse(res.body)['detail'] rescue res.body)
      raise "#{res.code} #{path}: #{detail.is_a?(Hash) ? detail['message'] || detail : detail}"
    end
  end

  # Where each character of [text] is spoken in the audio file at [path],
  # measured from the audio itself: far closer than the timings a
  # generation reports about its own output. Billed like speech to text,
  # a few credits a minute. Returns { 'characters' => [{text, start, end}],
  # 'words' => [...], 'loss' => n }.
  def align(path, text)
    uri = URI("#{API}/v1/forced-alignment")
    attempts = 0
    loop do
      req = Net::HTTP::Post.new(uri)
      req['xi-api-key'] = key!
      File.open(path, 'rb') do |file|
        req.set_form([['file', file, { filename: File.basename(path), content_type: 'audio/mpeg' }],
                      ['text', text]], 'multipart/form-data')
        res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 300) { |h| h.request(req) }
        return JSON.parse(res.body) if res.is_a?(Net::HTTPSuccess)

        attempts += 1
        if (res.code == '429' || res.code.start_with?('5')) && attempts < 5
          sleep(2**attempts)
          next
        end
        raise "#{res.code} forced-alignment: #{res.body[0, 300]}"
      end
    end
  end

  # What is heard in the audio file at [path], as text in [lang]. Billed like
  # forced alignment, a few credits a minute.
  def transcribe(path, lang)
    attempts = 0
    loop do
      req = Net::HTTP::Post.new(URI("#{API}/v1/speech-to-text"))
      req['xi-api-key'] = key!
      File.open(path, 'rb') do |file|
        req.set_form([['file', file, { filename: File.basename(path), content_type: 'audio/mpeg' }],
                      %w[model_id scribe_v2], ['language_code', lang], %w[tag_audio_events false]],
                     'multipart/form-data')
        res = Net::HTTP.start(req.uri.host, req.uri.port, use_ssl: true, read_timeout: 300) { |h| h.request(req) }
        return JSON.parse(res.body)['text'] if res.is_a?(Net::HTTPSuccess)

        attempts += 1
        if (res.code == '429' || res.code.start_with?('5')) && attempts < 5
          sleep(2**attempts)
          next
        end
        raise "#{res.code} speech-to-text: #{res.body[0, 300]}"
      end
    end
  end

  # Credits used and allowed this billing period, and when it resets.
  def balance
    sub = JSON.parse(request(:get, '/v1/user/subscription').body)
    { used: sub['character_count'], limit: sub['character_limit'],
      resets: sub['next_character_count_reset_unix'] && Time.at(sub['next_character_count_reset_unix']) }
  end
end
