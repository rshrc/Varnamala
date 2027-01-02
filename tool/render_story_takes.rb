#!/usr/bin/env ruby
# frozen_string_literal: true

# Records story scenes as one continuous take each, with ElevenLabs'
# text-to-dialogue: every line of a panel performed together, in its
# characters' voices, so an argument sounds like one.
#
#   ruby tool/render_story_takes.rb --lang kn --episode s1e01 --dry-run
#   ruby tool/render_story_takes.rb --lang kn --episode s1e01
#   ruby tool/render_story_takes.rb --lang kn --episode s1e01 --retime   # re-measure, no credits
#   ruby tool/render_story_takes.rb --series riya-in-chennai --lang ta --episode s1e01 --panels p2
#
# Writes, per take (a panel; a long panel is split at a line):
#   assets/stories/<series>/audio/<lang>/takes/<episode>-<panel>.mp3    (not in git)
#   assets/stories/<series>/audio/<lang>/takes/<episode>-<panel>.json   what ElevenLabs
#       returned, minus the audio, so --retime can re-measure for free
#   stories/<series>/takes/<lang>/<episode>.yaml    where each line starts
#       and ends in its take, and each word's timing within the line
#
# The take is never cut. Lines are found in it: ElevenLabs' alignment says
# roughly where each word is, and the boundary between two lines goes in the
# middle of the real silence between them (ffmpeg silencedetect), so a line
# played on its own starts and stops in quiet.
#
# The build (tool/story_build.rb) plays a line from its take whenever it has
# one, and tool/story_audio_site.rb push uploads the takes beside the line
# recordings, which stay as the fallback.

require 'base64'
require 'fileutils'
require 'json'
require 'open3'
require 'optparse'
require_relative 'lib/eleven_labs'
require_relative 'lib/stories'
require_relative 'lib/story_takes'

ROOT = File.expand_path('..', __dir__)
PUNCTUATION = /[.,!?;:।॥۔،؟¿¡…"“”‘’]/

opts = { series: 'dev-in-the-city', langs: %w[kn], episodes: nil, panels: nil, dry: false, force: false,
         retime: false, max_credits: 3000, concurrency: 4 }
OptionParser.new do |o|
  o.banner = 'usage: ruby tool/render_story_takes.rb --lang kn --episode s1e01 [options]'
  o.on('--series NAME', 'dev-in-the-city (default), riya-in-chennai') { |v| opts[:series] = v }
  o.on('--lang LIST') { |v| opts[:langs] = v.split(',') }
  o.on('--panels LIST', 'only these scenes: p2,p6 (a sample)') { |v| opts[:panels] = v.split(',') }
  o.on('--episode LIST') { |v| opts[:episodes] = v.split(',') }
  o.on('--dry-run') { opts[:dry] = true }
  o.on('--force', 're-record even if unchanged') { opts[:force] = true }
  o.on('--retime', 'measure the takes already recorded again; spends nothing') { opts[:retime] = true }
  o.on('--max-credits N', Integer) { |v| opts[:max_credits] = v }
  o.on('--concurrency N', Integer, 'takes recorded at once (default 4)') { |v| opts[:concurrency] = v }
end.parse!
abort 'Name the episodes: --episode s1e01' unless opts[:episodes]

begin
  Stories.build(opts[:series])
rescue Stories::Error => e
  abort e.message
end
series_dir = File.join(ROOT, 'assets/stories', opts[:series])
voices = Stories::Voices.load(opts[:series])

def word_key(native) = native.gsub(PUNCTUATION, '').strip

# ------------------------------------------------------------------ plan

jobs = []
books = {}
opts[:langs].each do |lang|
  books[lang] = Stories::Takes.load(opts[:series], lang)
  opts[:episodes].each do |episode|
    scene = JSON.parse(File.read(File.join(series_dir, episode, "#{episode}.scene.json")))
    telling = JSON.parse(File.read(File.join(series_dir, episode, 'tellings', "#{lang}.telling.json")))
    natives = telling['beats'].transform_values { |line| line['n'] }
    Stories::Takes.plan(episode, scene['beats'], natives, voices, lang).each do |take|
      next if opts[:panels] && !opts[:panels].include?(take[:id].split('-').last.split('.').first)

      inputs = take[:inputs].map { |i| i.merge(tokens: telling['beats'].fetch(i[:beat])['tokens']) }
      jobs << { lang: lang, id: take[:id], inputs: inputs, fingerprint: take[:fingerprint],
                dir: File.join(series_dir, 'audio', lang, 'takes') }
    end
  end
end

todo =
  if opts[:retime]
    jobs.select { |j| File.exist?(File.join(j[:dir], "#{j[:id]}.json")) }
  else
    jobs.reject { |j| !opts[:force] && books[j[:lang]].take(j[:id])&.fingerprint == j[:fingerprint] }
  end
credits = opts[:retime] ? 0 : todo.sum { |j| j[:inputs].sum { |i| i[:text].length } }
puts "#{jobs.size} takes, #{todo.size} to #{opts[:retime] ? 'measure again' : 'record'}, about #{credits} credits"
if opts[:dry]
  todo.each { |j| puts "  #{j[:lang]} #{j[:id]}: #{j[:inputs].size} lines, #{j[:inputs].sum { |i| i[:text].length }} chars" }
  exit
end
abort "That is over --max-credits #{opts[:max_credits]}. Raise it to go ahead." if credits > opts[:max_credits]

# ------------------------------------------------------------------ measure

def duration(path)
  out, = Open3.capture2('ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', path)
  out.to_f
end

# Stretches of real silence in the take: [[start, end], ...] in seconds.
def silences(path)
  _, log, = Open3.capture3('ffmpeg', '-v', 'info', '-i', path, '-af', 'silencedetect=noise=-35dB:d=0.05',
                           '-f', 'null', '-')
  starts = log.scan(/silence_start: ([\d.]+)/).flatten.map(&:to_f)
  ends = log.scan(/silence_end: ([\d.]+)/).flatten.map(&:to_f)
  starts.zip(ends).select { |a, b| a && b }
end

# Each line's tokens as [start, end] seconds in the take, found in the
# alignment in order. The audio tags are in the alignment too, so tokens are
# searched for rather than counted.
def word_times(alignment, inputs)
  chars = alignment['characters']
  starts = alignment['character_start_times_seconds']
  ends = alignment['character_end_times_seconds']
  joined = +''
  owner = []
  chars.each_with_index do |c, i|
    joined << c
    c.length.times { owner << i }
  end
  cursor = 0
  inputs.map do |input|
    input[:tokens].map do |token|
      key = word_key(token['n'])
      at = key.empty? ? nil : joined.index(key, cursor)
      next nil unless at

      last = at + key.length - 1
      cursor = last + 1
      [starts[owner[at]], ends[owner[last]]]
    end
  end
end

# Where each line starts and ends in the take, in seconds: lines share their
# boundaries, so none overlaps the next, and each boundary sits in the middle
# of the silence between the two lines' words.
#
# Lines from [tail] on have no usable timings (ElevenLabs stopped timing
# partway through the take), so they are found in the waveform alone.
def boundaries(words, inputs, tail, segments, quiet, total, label)
  # The last timed line is where the timing gave out, so only its start is
  # trusted; it is found by ear with the lines after it.
  by_ear = tail < words.size ? [tail - 1, 0].max : words.size
  spans = segments.group_by { |s| s['dialogue_input_index'] }.transform_values do |ss|
    [ss.map { |s| s['start_time_seconds'] }.min, ss.map { |s| s['end_time_seconds'] }.max]
  end
  # A line ElevenLabs could not time in the middle of a take falls back on
  # its segment: when its voice starts and stops.
  ends = words.each_with_index.map { |w, i| (!untimed?(w) && w.compact.map(&:last).max) || spans.dig(i, 1) }
  starts = words.each_with_index.map { |w, i| (!untimed?(w) && w.compact.map(&:first).min) || spans.dig(i, 0) }
  cuts = (0...[by_ear, words.size - 1].min).map do |i|
    said = ends[i]
    next_said = starts[i + 1]
    # The turn: the longest pause between one line's last word and the next
    # line's first. A laugh or a sigh before a line (its audio tag) is sound
    # with a pause either side, and stays with the line it starts.
    between = quiet.select { |a, b| a >= said - 0.05 && b <= next_said + 0.05 }
    next (between.max_by { |a, b| b - a }.sum / 2) unless between.empty?

    guess = (said + next_said) / 2
    low = [said, next_said].min - 0.25
    high = [said, next_said].max + 0.25
    near = quiet.select { |a, b| b >= low && a <= high }
    best = near.max_by { |a, b| (b - a) - ((a + b) / 2 - guess).abs }
    if best
      (best[0] + best[1]) / 2
    else
      warn "  #{label}: no silence between lines #{i + 1} and #{i + 2}; they run together"
      guess
    end
  end
  if by_ear < words.size
    from = by_ear.zero? ? 0.0 : cuts.last
    cuts.concat(split_by_ear(inputs[by_ear..], from, total, quiet, label))
  end
  edges = [0.0, *cuts, total]
  (0...words.size).map { |i| [edges[i], edges[i + 1]] }
end

# Spoken length of a line, for sharing out untimed audio: its text without
# the audio tags.
def spoken_length(input) = [input[:text].gsub(/\[[^\]]*\]/, '').strip.length, 1].max

# Cuts [from, to] into one stretch per input, using only the waveform: the
# cuts go in real silences, preferring the long pauses between turns, so that
# each line's share of the time is close to its share of the text. Tries
# every way of placing the cuts and keeps the best.
def split_by_ear(inputs, from, to, quiet, label)
  count = inputs.size
  return [] if count < 2

  lengths = inputs.map { |i| spoken_length(i) }
  expected = lengths.map { |l| (to - from) * l / lengths.sum }
  gaps = quiet.select { |a, b| a > from + 0.2 && b < to - 0.2 && b - a >= 0.1 }.map { |a, b| [(a + b) / 2, b - a] }
  if gaps.size < count - 1
    warn "  #{label}: too few pauses for #{count} untimed lines; shared out by length"
    at = from
    return expected[0..-2].map { |d| at += d }
  end

  # best[j][c]: least cost with cut j at gap c; cost weighs how far each line
  # strays from its expected length against how short the pause it ends at is.
  misfit = ->(seconds, i) { ((seconds - expected[i]) / expected[i])**2 }
  pause = ->(length) { -0.3 * Math.log(length / 0.1) }
  best = Array.new(count - 1) { {} }
  gaps.each_with_index do |(at, length), c|
    best[0][c] = [misfit.(at - from, 0) + pause.(length), nil]
  end
  (1...count - 1).each do |j|
    gaps.each_with_index do |(at, length), c|
      options = best[j - 1].filter_map do |p, (cost, _)|
        gaps[p][0] < at ? [cost + misfit.(at - gaps[p][0], j) + pause.(length), p] : nil
      end
      best[j][c] = options.min_by(&:first) unless options.empty?
    end
  end
  last = best[count - 2].min_by { |c, (cost, _)| cost + misfit.(to - gaps[c][0], count - 1) }&.first
  return expected[0..-2].each_with_object([]) { |d, out| out << ((out.last || from) + d) } unless last

  picks = [last]
  (count - 2).downto(1) { |j| picks.unshift(best[j][picks.first][1]) }
  picks.map { |c| gaps[c][0] }
end

# ElevenLabs sometimes stops timing before the take ends: the last line's
# characters all share one instant. A line like that, or with words it could
# not find, has its words spread by length over the speech actually heard
# between its boundaries, and is marked estimated.
def untimed?(times)
  times.any?(&:nil?) || times.sum { |a, b| b - a } < 0.05 * times.size
end

def estimate(tokens, text, from, to, quiet)
  lead = quiet.find { |a, b| a <= from + 0.02 && b > from }
  tail = quiet.reverse.find { |a, b| b >= to - 0.02 && a < to }
  start = lead ? lead[1] : from
  stop = tail ? tail[0] : to
  stop = to if stop <= start

  # A line's sentences are separate bursts of sound: give each sentence the
  # stretch between the line's longest pauses, one pause per sentence break.
  sentences = sentence_groups(tokens, text.gsub(/\[[^\]]*\]/, ''))
  pauses = quiet.select { |a, b| b - a >= 0.25 && a > start && b < stop }
                .max_by(sentences.size - 1) { |a, b| b - a }.sort
  sentences = [tokens.each_index.to_a] if pauses.size < sentences.size - 1
  edges = [start, *pauses.flatten, stop]
  sentences.each_with_index.flat_map do |indices, s|
    spread(indices.map { |i| tokens[i] }, edges[2 * s], edges[(2 * s) + 1])
  end
end

# Words shared out over [start, stop] by length, a short gap between each.
def spread(tokens, start, stop)
  weights = tokens.map { |t| [word_key(t['n']).length, 1].max }
  at = start
  weights.map do |w|
    length = (stop - start) * w / weights.sum
    [at, [at + length - 0.04, at].max].tap { at += length }
  end
end

# Token indices grouped by the sentence of [native] each is in.
def sentence_groups(tokens, native)
  cursor = 0
  sentence = tokens.map do |token|
    at = native.index(token['n'], cursor) || cursor
    cursor = at + token['n'].length
    native[0...at].scan(/[.!?।॥](?=\s|\z)/).size
  end
  tokens.each_index.chunk_while { |a, b| sentence[a] == sentence[b] }.to_a
end

# The take's text as spoken, measured against its audio by ElevenLabs' forced
# alignment: the timings a dialogue generation reports about itself can be a
# second out, or stop partway. Kept beside the take, so it is paid for once
# (a few credits a minute).
def forced_alignment(job, path)
  cache = path.sub(/\.mp3\z/, '.align.json')
  unless File.exist?(cache)
    text = job[:inputs].map { |i| i[:text].gsub(/\[[^\]]*\]/, '').squeeze(' ').strip }.join(' ')
    File.write(cache, JSON.pretty_generate(ElevenLabs.align(path, text)))
  end
  chars = JSON.parse(File.read(cache))['characters']
  { 'characters' => chars.map { |c| c['text'] },
    'character_start_times_seconds' => chars.map { |c| c['start'] },
    'character_end_times_seconds' => chars.map { |c| c['end'] } }
rescue StandardError => e
  warn "  #{job[:id]}: forced alignment failed (#{e.message}); using the generation's own timings"
  nil
end

def measure(job, body, path)
  words = word_times(forced_alignment(job, path) || body['alignment'], job[:inputs])
  quiet = silences(path)
  # Where ElevenLabs stopped timing: the first of the untimed lines at the end.
  tail = (words.rindex { |w| !untimed?(w) } || -1) + 1
  clips = boundaries(words, job[:inputs], tail, body['voice_segments'] || [], quiet, duration(path), job[:id])
  job[:inputs].each_with_index.to_h do |input, i|
    from, to = clips[i]
    estimated = i >= tail || untimed?(words[i])
    # The line the timing gave out in keeps its word times only if they agree
    # with where the ear says it ends.
    if i == tail - 1 && tail < words.size
      said = words[i].compact.map(&:last).max
      quiet_end = quiet.reverse.find { |a, b| b >= to - 0.02 && a < to }&.first || to
      estimated ||= (quiet_end - said).abs > 0.35
    end
    if estimated
      warn "  #{job[:id]} #{input[:beat]}: ElevenLabs did not time it; words estimated from the audio"
      words[i] = estimate(input[:tokens], input[:text], from, to, quiet)
    end
    # The boundaries come from the waveform, the word times from ElevenLabs'
    # alignment, which can run a few ms into the silence after a line; the
    # waveform is the truth, so a word ends by the end of its line.
    clip = [(from * 1000).round, (to * 1000).round]
    length = clip.last - clip.first
    timings = words[i].map do |t|
      [((t[0] - from) * 1000).round.clamp(0, length), ((t[1] - from) * 1000).round.clamp(0, length)]
    end
    [input[:beat], Stories::Takes::Line.new(job[:id], clip, timings, estimated ? 'estimated' : nil)]
  end
end

# ------------------------------------------------------------------ record

# Writes a take, raised by the series' gain_db. The limiter catches the peaks
# of a shout, so a raised take never clips.
def write_take(path, bytes, gain, output_format)
  return File.binwrite(path, bytes) if gain.zero?

  loud = "#{path}.loud"
  File.binwrite(loud, bytes)
  _, log, status = Open3.capture3('ffmpeg', '-v', 'error', '-y', '-i', loud, '-af',
                                  "volume=#{gain}dB,alimiter=limit=0.9:level=disabled",
                                  '-b:a', "#{output_format.split('_').last}k", path)
  raise "ffmpeg: #{log}" unless status.success?
ensure
  FileUtils.rm_f(loud) if loud
end

# Raising a take means encoding it again, so it is fetched at a higher
# bitrate and only the final encode is lossy at the series' own.
fetch_format = voices.gain_db.zero? ? voices.output_format : 'mp3_44100_192'

spent = 0
failures = []
lock = Mutex.new
queue = Queue.new
todo.each { |job| queue << job }
record = lambda do |job|
  FileUtils.mkdir_p(job[:dir])
  audio = File.join(job[:dir], "#{job[:id]}.mp3")
  meta = File.join(job[:dir], "#{job[:id]}.json")
  begin
    if opts[:retime]
      body = JSON.parse(File.read(meta))
    else
      res = ElevenLabs.request(
        :post, '/v1/text-to-dialogue/with-timestamps',
        query: { output_format: fetch_format },
        body: { inputs: job[:inputs].map { |i| { text: i[:text], voice_id: i[:voice] } },
                model_id: voices.model, language_code: job[:lang],
                settings: { stability: voices.settings['stability'] } }
      )
      body = JSON.parse(res.body)
      write_take(audio, Base64.decode64(body.delete('audio_base64')), voices.gain_db, voices.output_format)
      File.write(meta, JSON.pretty_generate(body))
      FileUtils.rm_f(audio.sub(/\.mp3\z/, '.align.json')) # measured against the old audio
      lock.synchronize { spent += (res['character-cost'] || job[:inputs].sum { |i| i[:text].length }).to_i }
    end
    lines = measure(job, body, audio)
    lock.synchronize do
      books[job[:lang]].record(job[:id], job[:fingerprint], lines)
      books[job[:lang]].save
      puts format('  ok  %s %-10s %2d lines, %.1fs', job[:lang], job[:id], job[:inputs].size, duration(audio))
    end
  rescue StandardError => e
    lock.synchronize { failures << "#{job[:lang]} #{job[:id]}: #{e.message}" }
  end
end
Array.new(opts[:concurrency].clamp(1, 8)) do
  Thread.new do
    while (job = (queue.pop(true) rescue nil))
      record.call(job)
    end
  end
end.each(&:join)

puts "spent #{spent} credits" unless opts[:retime]
unless failures.empty?
  warn "#{failures.size} failed:"
  failures.each { |f| warn "  #{f}" }
  exit 1
end
