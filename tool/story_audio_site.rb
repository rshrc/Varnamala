#!/usr/bin/env ruby
# frozen_string_literal: true

# The stories' recordings, served from Cloudflare Pages: one project per language
# (katha-audio-kn, katha-audio-hi, ...), free, with no bandwidth limit.
#
#   source ~/.katha/cloudflare.env       # CLOUDFLARE_API_TOKEN, CLOUDFLARE_ACCOUNT_ID
#
#   ruby tool/story_audio_site.rb status              # what is live, per language
#   ruby tool/story_audio_site.rb plan kn             # what a push would send, nothing uploaded
#   ruby tool/story_audio_site.rb push                # every language: create if needed, upload changes
#   ruby tool/story_audio_site.rb push kn --message "s2e03 re-recorded"
#   ruby tool/story_audio_site.rb verify hi           # fetch a sample from the live site and check it
#   ruby tool/story_audio_site.rb pull                # download recordings this checkout lacks
#
# The MP3s are not in git. stories/<series>/recordings/<lang>/ is: it says
# which recordings exist, and `pull` fetches any a fresh checkout lacks from
# the live site. The app's word index (words/index.json) is generated from it
# at push time.
#
# A push stages one language's folder (assets/stories/<series>/audio/<lang>/)
# with a _headers file, then hands it to Wrangler, which uploads only the files
# Cloudflare has not seen. Re-recording five lines and pushing sends five files.
# A deployment is the whole site, so a push first pulls anything the indexes
# list but this checkout lacks, and refuses to go ahead if it still cannot:
# pushing an incomplete folder would delete those files from the live site.
#
# What the live site holds, per language, at https://<project>.pages.dev/:
#   <episode>-<beat>.mp3     a line          (the telling's "audio/<lang>/..." minus the prefix)
#   takes/<episode>-<p>.mp3  a whole scene in one take (tool/render_story_takes.rb)
#   words/<hash>.mp3         a single word
#   words/index.json         word -> file, which the app reads

require 'fileutils'
require 'json'
require 'net/http'
require 'optparse'
require 'tmpdir'
require 'uri'
require_relative 'lib/cloudflare_pages'
require_relative 'lib/stories'

ROOT = File.expand_path('..', __dir__)
# Each language's stories belong to one series (its own city and newcomer):
# kn and hi are Dev in the City, ta is Riya in Chennai.
SERIES_ROOT = File.join(ROOT, 'assets', 'stories')

# Browsers keep a recording for a day and may use it for a week while they
# check for a newer one in the background: a re-recorded line reaches
# everyone within a day, and nobody waits on the network to hear a line twice.
# The word index is small and changes when words are added, so it is kept
# fresher.
# Pages applies every rule that matches a path, so without the `!` line the
# index got both Cache-Control headers joined into one, and browsers obey the
# first max-age: a year (course audio) or a day (stories) instead of five
# minutes. `! Cache-Control` drops the inherited one first.
HEADERS = <<~HEADERS
  /*
    Access-Control-Allow-Origin: *
    Cache-Control: public, max-age=86400, stale-while-revalidate=604800
    X-Content-Type-Options: nosniff
  /words/index.json
    ! Cache-Control
    Cache-Control: public, max-age=300, stale-while-revalidate=86400
HEADERS

module StoryAudioSite
  module_function

  def project_name(lang) = "katha-audio-#{lang}"

  def languages = Stories.series_list.flat_map { |series| Stories::Voices.load(series).languages }

  # The series [lang] is told in.
  def series_of(lang)
    Stories.series_list.find { |series| Stories::Voices.load(series).languages.include?(lang) } or
      raise ArgumentError, "no series is told in #{lang}"
  end

  # Where this checkout keeps a language's MP3s (not in git).
  def source_dir(lang) = File.join(SERIES_ROOT, series_of(lang), 'audio', lang)

  def recordings(lang) = Stories::Recordings.load(series_of(lang), lang)

  # Every recording the site should serve: lines and words from
  # stories/<series>/recordings/, and scenes recorded in one take from
  # stories/<series>/takes/ (takes/<episode>-<panel>.mp3).
  def expected(lang) = (recordings(lang).files + Stories::Takes.load(series_of(lang), lang).files).sort

  def missing(lang) = expected(lang).reject { |path| File.exist?(File.join(source_dir(lang), path)) }

  # Copies (by hard link, so it costs nothing) a language's recordings into a
  # fresh folder, with the app's word index and the _headers file, and
  # yields it. Only recordings the stories list go up: a stray local file
  # does not.
  def stage(lang)
    Dir.mktmpdir("story-#{lang}-") do |dir|
      expected(lang).each do |path|
        target = File.join(dir, path)
        FileUtils.mkdir_p(File.dirname(target))
        source = File.join(source_dir(lang), path)
        begin
          File.link(source, target)
        rescue SystemCallError
          FileUtils.cp(source, target)
        end
      end
      FileUtils.mkdir_p(File.join(dir, 'words'))
      File.write(File.join(dir, 'words', 'index.json'), JSON.generate(recordings(lang).word_index))
      File.write(File.join(dir, '_headers'), HEADERS)
      yield dir
    end
  end

  # Downloads [paths] from [base] into the language's folder, a few at a
  # time. Returns the ones that could not be fetched.
  def download(lang, base, paths, threads: 8)
    queue = Queue.new
    paths.each { |path| queue << path }
    failed = Queue.new
    done = 0
    lock = Mutex.new
    Array.new(threads) do
      Thread.new do
        while (path = begin; queue.pop(true); rescue ThreadError; nil; end)
          res = begin; fetch("#{base}#{path}"); rescue StandardError; nil; end
          if res&.code == '200'
            target = File.join(source_dir(lang), path)
            FileUtils.mkdir_p(File.dirname(target))
            File.binwrite(target, res.body)
          else
            failed << path
          end
          lock.synchronize do
            done += 1
            print "\r    #{done}/#{paths.size}" if (done % 25).zero? || done == paths.size
          end
        end
      end
    end.each(&:join)
    puts unless paths.empty?
    Array.new(failed.size) { failed.pop }
  end

  def human_size(bytes)
    units = %w[B KB MB GB]
    size = bytes.to_f
    unit = units.shift
    while size >= 1024 && units.any?
      size /= 1024
      unit = units.shift
    end
    format('%.1f %s', size, unit)
  end

  def local_summary(lang)
    paths = expected(lang).select { |path| File.exist?(File.join(source_dir(lang), path)) }
    bytes = paths.sum { |path| File.size(File.join(source_dir(lang), path)) }
    lines = paths.count { |path| !path.start_with?('words/') && path.end_with?('.mp3') }
    words = paths.count { |path| path.start_with?('words/') && path.end_with?('.mp3') }
    { files: paths.size, lines: lines, words: words, bytes: bytes }
  end

  # The site's address: Cloudflare normally uses the project name, but adds a
  # suffix when that name is already taken elsewhere on pages.dev.
  def site(project)
    "https://#{project['subdomain'] || "#{project['name']}.pages.dev"}/"
  end

  def fetch(url, method: Net::HTTP::Get)
    uri = URI(url)
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 30) do |http|
      http.request(method.new(uri))
    end
  end
end

# ------------------------------------------------------------------ commands

def status(pages, langs)
  live = pages.projects
  langs.each do |lang|
    name = StoryAudioSite.project_name(lang)
    local = StoryAudioSite.local_summary(lang)
    puts "#{lang}  #{name}"
    puts "    local   #{local[:lines]} lines, #{local[:words]} words, #{StoryAudioSite.human_size(local[:bytes])}"
    gap = StoryAudioSite.missing(lang).size
    puts "    missing #{gap} files the indexes list: ruby tool/story_audio_site.rb pull #{lang}" if gap.positive?
    project = live[name]
    unless project
      puts '    live    not created yet: ruby tool/story_audio_site.rb push ' + lang
      next
    end
    deployment = pages.latest_deployment(name)
    when_ = deployment ? deployment['created_on'] : 'never deployed'
    puts "    live    #{StoryAudioSite.site(project)}  (last push #{when_})"
  end
end

def plan(langs)
  langs.each do |lang|
    local = StoryAudioSite.local_summary(lang)
    puts "#{lang}: would stage #{local[:files]} files (#{local[:lines]} lines, #{local[:words]} words, " \
         "#{StoryAudioSite.human_size(local[:bytes])}) plus _headers for #{StoryAudioSite.project_name(lang)}."
    puts '    Wrangler then uploads only the files the project does not already have.'
  end
end

# Fetches every recording the indexes list but this checkout lacks.
# Returns false if some could not be found on the live site either.
def pull(pages, langs)
  live = pages.projects
  langs.all? do |lang|
    gap = StoryAudioSite.missing(lang)
    project = live[StoryAudioSite.project_name(lang)]
    if gap.empty?
      puts "#{lang}: nothing to pull"
      next true
    end
    unless project
      warn "#{lang}: #{gap.size} files missing and no live site to pull them from"
      next false
    end
    puts "#{lang}: pulling #{gap.size} files from #{StoryAudioSite.site(project)}"
    failed = StoryAudioSite.download(lang, StoryAudioSite.site(project), gap)
    failed.first(10).each { |path| warn "    not on the live site either: #{path}" }
    failed.empty?
  end
end

def push(pages, langs, message)
  langs.each do |lang|
    name = StoryAudioSite.project_name(lang)
    if StoryAudioSite.local_summary(lang)[:files].zero? && StoryAudioSite.expected(lang).empty?
      warn "#{lang}: nothing recorded, skipped"
      next
    end
    unless StoryAudioSite.missing(lang).empty? || pull(pages, [lang])
      abort "#{lang}: not pushing: this checkout lacks recordings the live site has, " \
            'and a push would delete them. Re-record them, or drop them from the index.'
    end
    local = StoryAudioSite.local_summary(lang)
    project = pages.ensure_project(name)
    puts "#{lang}: pushing #{local[:files]} files to #{StoryAudioSite.site(project)}"
    StoryAudioSite.stage(lang) { |dir| pages.deploy(name, dir, message: message) }
    verify(pages, [lang])
  end
end

# Fetches the word index and a sample of recordings from the live site and
# checks each arrives whole, as audio, with the headers the app relies on.
def verify(pages, langs)
  live = pages.projects
  ok = true
  langs.each do |lang|
    project = live[StoryAudioSite.project_name(lang)]
    unless project
      warn "#{lang}: no project yet"
      ok = false
      next
    end
    base = StoryAudioSite.site(project)
    index = StoryAudioSite.fetch("#{base}words/index.json")
    words = index.code == '200' ? JSON.parse(index.body).fetch('words', {}) : {}
    checks = [['words/index.json', index, 'application/json']]
    problems = []
    problems << 'live word index differs from the recordings' unless words == StoryAudioSite.recordings(lang).word_index['words']
    sample = StoryAudioSite.expected(lang).sample(6, random: Random.new(lang.sum))
    sample.each { |path| checks << [path, StoryAudioSite.fetch("#{base}#{path}"), 'audio/mpeg'] }
    checks.each do |path, res, type|
      local = File.join(StoryAudioSite.source_dir(lang), path)
      problems = []
      problems << "HTTP #{res.code}" unless res.code == '200'
      problems << "type #{res['content-type']}" unless res['content-type'].to_s.start_with?(type)
      problems << 'no CORS header' unless res['access-control-allow-origin'] == '*'
      if path.end_with?('.mp3') && File.exist?(local) && res.body.bytesize != File.size(local)
        problems << "#{res.body.bytesize} bytes, expected #{File.size(local)}"
      end
      ok &&= problems.empty?
      puts "    #{problems.empty? ? 'ok ' : 'BAD'}  #{path}#{problems.empty? ? '' : "  (#{problems.join(', ')})"}"
    end
    puts "    #{words.size} words in the live index#{problems.empty? ? '' : "  BAD: #{problems.join(', ')}"}"
    ok &&= problems.empty?
  end
  exit 1 unless ok
end

# ------------------------------------------------------------------ main

message = nil
parser = OptionParser.new do |o|
  o.banner = 'usage: ruby tool/story_audio_site.rb status|plan|push|pull|verify [lang ...] [--message TEXT]'
  o.on('--message TEXT', 'note shown on the Cloudflare deployment') { |v| message = v }
end
args = parser.parse(ARGV)
command = args.shift or abort parser.banner
langs = args.empty? ? StoryAudioSite.languages : args
unknown = langs - StoryAudioSite.languages
abort "unknown language: #{unknown.join(', ')} (known: #{StoryAudioSite.languages.join(', ')})" unless unknown.empty?

begin
  case command
  when 'plan' then plan(langs)
  when 'status' then status(CloudflarePages.from_env, langs)
  when 'push' then push(CloudflarePages.from_env, langs, message)
  when 'verify' then verify(CloudflarePages.from_env, langs)
  when 'pull' then exit(pull(CloudflarePages.from_env, langs) ? 0 : 1)
  else abort parser.banner
  end
rescue CloudflarePages::Error => e
  abort e.message
end
