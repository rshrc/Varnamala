# frozen_string_literal: true

require 'fileutils'
require 'yaml'

module KathaStory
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

    attr_reader :series, :lang, :takes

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

    # The take a beat of [episode] was recorded in, if any.
    def line(episode, beat)
      @takes.each do |id, take|
        next unless id.start_with?("#{episode}-")

        found = take.lines[beat]
        return found if found
      end
      nil
    end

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
          # #{episode} in #{language}, one take per scene. Written by tool/render_katha_takes.rb; don't edit.
          # beat: where the line starts-ends in the take, then each word's start-end from the line's start (ms)
        HEAD
        path = File.join(dir, "#{episode}.yaml")
        File.write(path, text) unless File.exist?(path) && File.read(path) == text
      end
    end
  end
end
