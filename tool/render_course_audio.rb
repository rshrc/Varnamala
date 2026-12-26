#!/usr/bin/env ruby
# frozen_string_literal: true

# Records the lines lessons read aloud, with ElevenLabs, so a course is heard
# in a real voice and not the device's text-to-speech.
#
#   export ELEVENLABS_API_KEY=...                         # never commit it
#   ruby tool/render_course_audio.rb check kannada        # what has script, what is missing
#   ruby tool/render_course_audio.rb balance              # credits left this period
#   ruby tool/render_course_audio.rb kannada --dry-run    # what it would send, and the cost
#   ruby tool/render_course_audio.rb kannada --limit 10   # a sample to listen to first
#   ruby tool/render_course_audio.rb kannada              # everything not yet recorded
#   ruby tool/render_course_audio.rb kannada --course basics,words
#
# Reads what the courses say from assets/courses/<language>/, and how each line
# is written from course_audio/<language>/<course>.yaml (see tool/lib/course_audio.rb).
# Writes the MP3s to course_audio/<language>/audio/ (not in git) and the
# ledger, course_audio/<language>/recordings.yaml (in git). Then push them:
#
#   ruby tool/course_audio_cdn.rb push kannada
#
# A line already in the ledger under the same file name is skipped, so
# re-running records only what changed. --max-credits refuses a run that
# would cost more.

require 'base64'
require 'fileutils'
require 'optparse'
require_relative 'lib/audio_tail'
require_relative 'lib/course_audio'
require_relative 'lib/eleven_labs'

opts = { dry: false, force: false, max_credits: 40_000, concurrency: 3, limit: nil, courses: nil }
parser = OptionParser.new do |o|
  o.banner = 'usage: ruby tool/render_course_audio.rb [check|balance] LANGUAGE [options]'
  o.on('--dry-run', 'list what would be recorded and the cost') { opts[:dry] = true }
  o.on('--force', 're-record even if recorded') { opts[:force] = true }
  o.on('--course LIST', 'only these courses: basics,words') { |v| opts[:courses] = v.split(',') }
  o.on('--limit N', Integer, 'record at most N lines') { |v| opts[:limit] = v }
  o.on('--max-credits N', Integer) { |v| opts[:max_credits] = v }
  o.on('--concurrency N', Integer) { |v| opts[:concurrency] = v }
end
parser.parse!

command = %w[check balance].include?(ARGV.first) ? ARGV.shift : 'record'

if command == 'balance'
  b = ElevenLabs.balance
  puts "#{b[:limit] - b[:used]} credits left (#{b[:used]} of #{b[:limit]} used), resets #{b[:resets]}"
  exit
end

languages = ARGV.empty? ? CourseAudio.languages : ARGV
languages.each { |language| CourseAudio.language!(language) }

# ------------------------------------------------------------------ check

# Spoken lines with no script, script for lines no course says, and script
# that strays outside its own alphabet. Returns false if anything is missing
# or malformed.
def check(language, quiet: false)
  spoken = CourseAudio.spoken(language)
  script = CourseAudio.script(language)
  missing = spoken.keys.reject { |line| script.key?(line) }
  stale = script.keys.reject { |line| spoken.key?(line) }
  strays = script.filter_map do |roman, native|
    bad = CourseAudio.foreign_characters(language, native)
    "#{roman} -> #{native}  (#{bad.join(' ')})" unless bad.empty? && !native.empty?
  end

  unless quiet && missing.empty? && strays.empty?
    puts "#{language}: #{spoken.size} lines spoken, #{spoken.size - missing.size} have script"
    missing.group_by { |line| spoken[line] }.each do |course, lines|
      puts "  #{course}: #{lines.size} without script, e.g. #{lines.first(3).map(&:inspect).join(', ')}"
    end
  end
  puts "  #{stale.size} lines of script no course says (edited or removed?): #{stale.first(5).inspect}" unless stale.empty?
  strays.each { |s| puts "  not in the script's alphabet: #{s}" }
  missing.empty? && strays.empty?
end

if command == 'check'
  ok = languages.map { |language| check(language) }.all?
  exit(ok ? 0 : 1)
end

# ------------------------------------------------------------------ plan

v = CourseAudio.voices
jobs = []
ledgers = {}
languages.each do |language|
  check(language, quiet: true)
  spoken = CourseAudio.spoken(language)
  script = CourseAudio.script(language)
  ledger = ledgers[language] = CourseAudio.recordings(language)
  # Lines no course says any more leave the ledger, and the site with them.
  ledger.select! { |roman, _| spoken.key?(roman) }
  spoken.each do |roman, course|
    next if opts[:courses] && !opts[:courses].include?(course)

    native = script[roman] or next
    file = CourseAudio.file_for(language, native, course)
    on_disk = File.exist?(File.join(CourseAudio.audio_dir(language), file))
    # A matching file name means it is recorded, whether or not this checkout
    # has the MP3: `course_audio_cdn.rb pull` fetches it.
    next if !opts[:force] && ledger[roman] == file
    # The same words in another line's recording (punctuation aside): reuse.
    if !opts[:force] && on_disk
      ledger[roman] = file
      next
    end

    jobs << { language: language, roman: roman, course: course, file: file,
              text: CourseAudio.utterance(native) }
  end
end
jobs = jobs.uniq { |j| [j[:language], j[:file]] } # one recording serves every line that says it
jobs = jobs.first(opts[:limit]) if opts[:limit]
credits = jobs.sum { |j| (j[:text].length * CourseAudio.model_for(j[:course], j[:language]).fetch('credit_rate', 1)).ceil }

puts "#{jobs.size} lines to record, about #{credits} credits"
if opts[:dry]
  jobs.each { |j| puts "  #{j[:course].ljust(14)} #{j[:roman]}  ->  #{j[:text]}" }
  exit
end
if credits > opts[:max_credits]
  abort "That is over --max-credits #{opts[:max_credits]}. Raise it to go ahead."
end

# ------------------------------------------------------------------ record

spent = 0
done = 0
failures = []
lock = Mutex.new
queue = Queue.new
jobs.each { |j| queue << j }
# Save the ledger as recordings land, so an interrupted run keeps what it paid for.
save = lambda do
  ledgers.each { |language, ledger| CourseAudio.save_recordings(language, ledger) }
end
workers = Array.new(opts[:concurrency]) do
  Thread.new do
    while (job = (queue.pop(true) rescue nil))
      begin
        language = job[:language]
        res = ElevenLabs.request(
          :post, "/v1/text-to-speech/#{CourseAudio.language!(language).fetch('voice')}",
          query: { output_format: v.fetch('output_format') },
          body: { text: job[:text], model_id: CourseAudio.model_for(job[:course], language).fetch('model'),
                  language_code: CourseAudio.code(language),
                  voice_settings: CourseAudio.model_for(job[:course], language).fetch('settings') }
        )
        dir = CourseAudio.audio_dir(language)
        FileUtils.mkdir_p(dir)
        File.binwrite(File.join(dir, job[:file]), res.body)
        # Dead air, and the click ElevenLabs sometimes leaves after it: a
        # tapped letter or word should end when the voice does.
        AudioTail.trim!(File.join(dir, job[:file]))
        lock.synchronize do
          spent += (res['character-cost'] || job[:text].length).to_i
          ledgers[language][job[:roman]] = job[:file]
          done += 1
          puts "  ok  #{done}/#{jobs.size}  #{job[:course].ljust(14)} #{job[:roman]}"
          save.call if (done % 20).zero?
        end
      rescue StandardError => e
        lock.synchronize { failures << "#{job[:roman]}: #{e.message}" }
      end
    end
  end
end
workers.each(&:join)

# Lines whose script matches a recording made for another line share it too.
languages.each do |language|
  script = CourseAudio.script(language)
  CourseAudio.spoken(language).each do |roman, course|
    next unless (native = script[roman])

    file = CourseAudio.file_for(language, native, course)
    ledgers[language][roman] ||= file if File.exist?(File.join(CourseAudio.audio_dir(language), file))
  end
end
save.call

puts "spent #{spent} credits"
puts "next: ruby tool/course_audio_cdn.rb push #{languages.join(' ')}"
unless failures.empty?
  warn "#{failures.size} failed:"
  failures.first(20).each { |f| warn "  #{f}" }
  exit 1
end
