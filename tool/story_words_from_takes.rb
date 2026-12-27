#!/usr/bin/env ruby
# frozen_string_literal: true

# Tap-to-hear words cut from the recorded scene takes, for no credits.
#
#   ruby tool/story_words_from_takes.rb --series sourav-in-bhubaneswar --lang or
#   ruby tool/story_words_from_takes.rb --series sourav-in-bhubaneswar --lang or --dry-run
#
# Every word a learner can tap is already spoken somewhere in a take, and the
# forced alignment in stories/<series>/takes/<lang>/<episode>.yaml says where.
# Each distinct word form is cut from its clearest occurrence (the longest one
# under MAX_MS, which is usually a stressed, unhurried reading) with a short
# fade either side, and written where tool/render_story_audio.rb would put a
# studio recording of it: assets/stories/<series>/audio/<lang>/words/.
#
# words.yaml records them under the settings CUT_FROM_TAKES, which no voice
# settings ever equal. So render_story_audio.rb still counts every one of them
# as unrecorded, and replaces them all with word-by-word studio recordings
# whenever it is next run with words: a cut word is a stand-in, not the goal.
# Run that to completion, though: a partial run saves only what it recorded,
# and the cut words drop out of the index until the rest are done.
#
# Push afterwards with: ruby tool/story_audio_site.rb push

require 'fileutils'
require 'json'
require 'open3'
require 'optparse'
require 'yaml'
require_relative 'lib/stories'

CUT_FROM_TAKES = 'cut-from-takes'
# Longer than this is a word stretched by a pause or a held vowel.
MAX_MS = 1600
# Shorter than this is a clipped word or an alignment that missed: used only
# for a word never spoken longer (a one-letter particle), and never under FLOOR_MS.
MIN_MS = 140
FLOOR_MS = 60
# Taken from either side of the aligned word: alignment ends sit tight on the
# last phoneme, and a word cut exactly there sounds swallowed.
LEAD_MS = 40
TAIL_MS = 90
FADE_S = 0.03

opts = { dry: false }
OptionParser.new do |o|
  o.banner = 'usage: story_words_from_takes.rb --series NAME --lang CODE [--dry-run]'
  o.on('--series NAME') { |v| opts[:series] = v }
  o.on('--lang CODE') { |v| opts[:lang] = v }
  o.on('--dry-run') { opts[:dry] = true }
end.parse!
abort 'give --series and --lang' unless opts[:series] && opts[:lang]

series = opts[:series]
lang = opts[:lang]
root = File.expand_path('..', __dir__)
assets = File.join(root, 'assets/stories', series)

begin
  Stories.build(series)
rescue Stories::Error => e
  abort e.message
end

def word_key(native) = native.gsub(Stories::PUNCTUATION, '').strip

# form -> best occurrence { take:, from:, to: } in ms within the take
best = {}
short = {}
Stories.episodes(series).each do |episode|
  takes_path = File.join(root, 'stories', series, 'takes', lang, "#{episode}.yaml")
  telling_path = File.join(assets, episode, 'tellings', "#{lang}.telling.json")
  next unless File.exist?(takes_path) && File.exist?(telling_path)

  beats = JSON.parse(File.read(telling_path))['beats']
  (YAML.safe_load_file(takes_path) || {}).each do |panel, rows|
    take = File.join(assets, 'audio', lang, 'takes', "#{panel}.mp3")
    next unless File.exist?(take)

    rows.each do |beat, row|
      next if beat == 'take'

      span, *words = row.to_s.split
      line_start = span.split('-').first.to_i
      tokens = beats.dig(beat, 'tokens') or next
      tokens.zip(words).each do |token, timing|
        next unless timing && timing != '-'

        form = word_key(token['n'])
        next if form.empty?

        from, to = timing.split('-').map(&:to_i)
        length = to - from
        next if length > MAX_MS || length < FLOOR_MS

        cut = { take: take, from: line_start + from, to: line_start + to, length: length }
        pool = length < MIN_MS ? short : best
        pool[form] = cut unless pool[form] && pool[form][:length] >= length
      end
    end
  end
end

short.each { |form, cut| best[form] ||= cut }

recordings = Stories::Recordings.load(series, lang)
studio = recordings.word_settings && recordings.word_settings != CUT_FROM_TAKES
abort "#{lang} already has studio-recorded words (#{recordings.word_settings}); not replacing them" if studio && !recordings.words.empty?

all_forms = Dir[File.join(assets, '*', 'tellings', "#{lang}.telling.json")].flat_map do |path|
  JSON.parse(File.read(path))['beats'].values.flat_map { |b| b['tokens'].map { |t| word_key(t['n']) } }
end.reject(&:empty?).uniq
missing = all_forms - best.keys

puts "#{best.size} of #{all_forms.size} words have a clean occurrence in a take"
puts "#{missing.size} have none: #{missing.first(30).join(' ')}#{missing.size > 30 ? ' ...' : ''}" unless missing.empty?
exit if opts[:dry]

dir = File.join(assets, 'audio', lang, 'words')
FileUtils.mkdir_p(dir)
failures = []
best.each do |form, cut|
  start = [cut[:from] - LEAD_MS, 0].max / 1000.0
  length = (cut[:to] + TAIL_MS) / 1000.0 - start
  out = File.join(dir, Stories::Recordings.word_file(form))
  fade = "afade=t=in:d=#{FADE_S},afade=t=out:st=#{(length - FADE_S).round(3)}:d=#{FADE_S}"
  _, err, status = Open3.capture3('ffmpeg', '-v', 'error', '-y', '-ss', start.round(3).to_s, '-t', length.round(3).to_s,
                                  '-i', cut[:take], '-af', fade, '-c:a', 'libmp3lame', '-b:a', '64k', out)
  if status.success?
    recordings.record_word(form, CUT_FROM_TAKES)
  else
    failures << "#{form}: #{err.lines.first}"
  end
end
recordings.save
Stories.build(series)

puts "cut #{best.size - failures.size} words into #{dir.sub("#{root}/", '')}"
unless failures.empty?
  warn "#{failures.size} failed:"
  failures.first(10).each { |f| warn "  #{f}" }
  exit 1
end
