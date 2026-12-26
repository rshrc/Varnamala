#!/usr/bin/env ruby
# frozen_string_literal: true

# Listens to recorded scene takes and checks the words are the script's: each
# take is transcribed (ElevenLabs Scribe) and compared with its lines. It
# catches a dropped line, a repeated one, or words the model made up. It says
# nothing about the acting: that still needs a person's ear.
#
#   ruby tool/check_story_takes.rb --series meera-in-kochi --lang ml
#   ruby tool/check_story_takes.rb --series meera-in-kochi --lang ml --episode s1e05
#
# A transcript is kept beside its take (<take>.heard.json, not in git), so an
# unchanged take is paid for once. Exits 1 if any take needs a listen.

require 'digest'
require 'json'
require 'optparse'
require_relative 'lib/eleven_labs'
require_relative 'lib/stories'
require_relative 'lib/story_takes'

opts = { series: 'dev-in-the-city', lang: 'kn', episodes: nil, concurrency: 4, floor: 0.85 }
OptionParser.new do |o|
  o.on('--series NAME') { |v| opts[:series] = v }
  o.on('--lang CODE') { |v| opts[:lang] = v }
  o.on('--episode LIST') { |v| opts[:episodes] = v.split(',') }
  o.on('--floor N', Float, 'how alike a line must be, 0 to 1 (default 0.85)') { |v| opts[:floor] = v }
end.parse!

root = File.expand_path('..', __dir__)
story = File.join(root, 'stories', opts[:series])
takes_dir = File.join(root, 'assets/stories', opts[:series], 'audio', opts[:lang], 'takes')
book = Stories::Takes.load(opts[:series], opts[:lang])

def letters(text) = text.unicode_normalize(:nfc).gsub(/\[[^\]]*\]/, '').gsub(/[^\p{L}\p{M}\p{N}]/, '').chars

# How much of [said] is found, in order, in [heard], from 0 to 1, and the
# share of [heard] that is not in [said] at all.
def compare(said, heard)
  row = Array.new(heard.size + 1, 0)
  said.each do |a|
    previous = 0
    heard.each_with_index do |b, j|
      above = row[j + 1]
      row[j + 1] = a == b ? previous + 1 : [above, row[j]].max
      previous = above
    end
  end
  common = row.last
  [common.fdiv([said.size, 1].max), (heard.size - common).fdiv([heard.size, 1].max)]
end

jobs = Queue.new
book.takes.each do |id, take|
  next if opts[:episodes] && !opts[:episodes].include?(id.split('-').first)

  jobs << [id, take]
end
lock = Mutex.new
rows = []
Array.new(opts[:concurrency]) do
  Thread.new do
    while (id, take = (jobs.pop(true) rescue nil))
      begin
        audio = File.join(takes_dir, "#{id}.mp3")
        text = YAML.safe_load_file(File.join(story, id.split('-').first, "#{opts[:lang]}.yaml"))
        said = take.lines.keys.map { |beat| text.dig(beat, 'say') }.join(' ')
        digest = Digest::SHA256.file(audio).hexdigest[0, 16]
        cache = audio.sub(/\.mp3\z/, '.heard.json')
        kept = File.exist?(cache) ? JSON.parse(File.read(cache)) : {}
        unless kept['audio'] == digest
          kept = { 'audio' => digest, 'heard' => ElevenLabs.transcribe(audio, opts[:lang]) }
          File.write(cache, JSON.pretty_generate(kept))
        end
        found, extra = compare(letters(said), letters(kept['heard']))
        lock.synchronize { rows << [id, found, extra, said, kept['heard']] }
      rescue StandardError => e
        lock.synchronize { rows << [id, 0.0, 0.0, '', "FAILED: #{e.message}"] }
      end
    end
  end
end.each(&:join)

suspect = rows.select { |_, found, extra, *| found < opts[:floor] || extra > 1 - opts[:floor] }.sort_by { |r| r[1] }
puts "#{rows.size} takes checked, #{suspect.size} to listen to"
suspect.each do |id, found, extra, said, heard|
  puts format("\n%s: %d%% of the script heard, %d%% of the audio unexpected", id, found * 100, extra * 100)
  puts "  script: #{said}", "  heard:  #{heard}"
end
exit 1 unless suspect.empty?
