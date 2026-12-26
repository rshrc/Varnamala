# frozen_string_literal: true

require 'fileutils'
require 'yaml'

module Stories
  # Scenes recorded as one continuous take: every line of a panel performed
  # together, so a reply answers the line before it in tone and timing.
  # Kept apart from the line-by-line recordings (Recordings), which stay the
  # fallback for anything without a take.
  #
  #   stories/<series>/takes/<lang>/s1e01.yaml
  #     s1e01-p2:
  #       take: 3f2a9c0e1b7d4a55
  #       b04: 0-2710  240-520 1120-1740
  #     (the take's fingerprint; then per line, where it starts-ends in the
  #      take, then each word's start-end measured from the line's start, in
  #      ms; a trailing "estimated" when ElevenLabs did not time the line and
  #      its words were spread over the speech heard)
  #
  # The MP3 is <take>.mp3 under takes/ on the language's site. Nothing is ever
  # cut out of it: the app plays it straight through and uses these times to
  # know which line is being said.
  class Takes
    Line = Struct.new(:take, :clip, :timings, :note)
    Take = Struct.new(:fingerprint, :lines) # lines: beat -> Line

    # ElevenLabs refuses a dialogue over its character limit or with more
    # than ten voices; a panel past either is split between two lines.
    MAX_CHARS = 1800
    MAX_VOICES = 10

    attr_reader :series, :lang, :takes

    # The takes [episode] is recorded in: each panel's lines performed
    # together, split where a panel is too long for one. [beats] are the
    # scene's beats, [natives] maps a beat to the line's native text. Each
    # take is { id:, inputs: [{ beat:, voice:, text: }], fingerprint: }.
    #
    # The recorder records from this plan, and the build checks a take
    # against it, so a take recorded from other words never plays.
    def self.plan(episode, beats, natives, voices, lang)
      beats.group_by { |b| b['panel'] }.flat_map do |panel, scene|
        groups = [[]]
        scene.each do |beat|
          input = { beat: beat['id'], voice: voices.voice(lang, beat['speaker']),
                    text: voices.spoken(natives.fetch(beat['id']), voices.tags(beat)) }
          group = groups.last
          chars = group.sum { |i| i[:text].length } + input[:text].length
          speakers = (group.map { |i| i[:voice] } | [input[:voice]]).size
          groups << [] if !group.empty? && (chars > MAX_CHARS || speakers > MAX_VOICES)
          groups.last << input
        end
        groups.each_with_index.map do |inputs, n|
          fingerprint = Voices.fingerprint(
            'dialogue', voices.model, voices.settings['stability'], voices.output_format, lang,
            inputs.map { |i| [i[:voice], i[:text]] }
          )
          { id: "#{episode}-#{panel}#{n.zero? ? '' : ".#{n + 1}"}", inputs: inputs, fingerprint: fingerprint }
        end
      end
    end

    def self.dir(series, lang) = File.join(SOURCE, series, 'takes', lang)

    def self.file(take) = "takes/#{take}.mp3"

    def self.load(series, lang) = new(series, lang).tap(&:read)

    def initialize(series, lang)
      @series = series
      @lang = lang
      @takes = {} # "s1e01-p2" -> Take
    end

    def dir = self.class.dir(series, lang)

    def take(id) = @takes[id]

    # Where [beat] is in its take, if the take still matches [plan] (from
    # Takes.plan): recorded from the same words, voices and settings. Matching
    # on the beat id alone would play an old recording under rewritten text.
    def line(plan, beat)
      planned = plan.find { |t| t[:inputs].any? { |i| i[:beat] == beat } } or return nil
      take = @takes[planned[:id]]
      take.lines[beat] if take && take.fingerprint == planned[:fingerprint]
    end

    # The takes of [plan] recorded from other words than the script has now.
    def stale(plan) = plan.select { |t| @takes[t[:id]] && @takes[t[:id]].fingerprint != t[:fingerprint] }

    def record(id, fingerprint, lines) = @takes[id] = Take.new(fingerprint, lines)

    def files = @takes.keys.map { |id| self.class.file(id) }

    def read
      Dir[File.join(dir, 's*e*.yaml')].each do |path|
        (YAML.safe_load_file(path) || {}).each do |id, rows|
          lines = {}
          rows.each do |beat, row|
            next if beat == 'take'

            clip, *times = row.to_s.split
            note = times.pop if times.last == 'estimated'
            timings = times.map { |t| t == '-' ? nil : t.split('-').map(&:to_i) }
            lines[beat] = Line.new(id, clip.split('-').map(&:to_i), timings, note)
          end
          @takes[id] = Take.new(rows['take'].to_s, lines)
        end
      end
    end

    def save
      FileUtils.mkdir_p(dir)
      language = Recordings::LANGUAGE_NAMES.fetch(lang, lang)
      @takes.keys.group_by { |id| id.split('-').first }.each do |episode, ids|
        blocks = ids.sort_by { |id| id.scan(/\d+/).map(&:to_i) }.map do |id|
          take = @takes[id]
          rows = take.lines.map do |beat, line|
            times = line.timings.map { |t| t ? t.join('-') : '-' }.join(' ')
            "  #{beat}: #{[line.clip.join('-'), times, line.note].compact.join('  ')}".rstrip
          end
          ["#{id}:", "  take: #{take.fingerprint}", *rows].join("\n")
        end
        text = <<~HEAD + blocks.join("\n\n") + "\n"
          # #{episode} in #{language}, one take per scene. Written by tool/render_story_takes.rb; don't edit.
          # beat: where the line starts-ends in the take, then each word's start-end from the line's start (ms)
        HEAD
        path = File.join(dir, "#{episode}.yaml")
        File.write(path, text) unless File.exist?(path) && File.read(path) == text
      end
    end
  end
end
