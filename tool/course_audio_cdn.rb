#!/usr/bin/env ruby
# frozen_string_literal: true

# Recorded lesson audio, served from Cloudflare Pages: one project per
# language (course-audio-kn, ...), separate from the stories' story audio.
#
#   source ~/.katha/cloudflare.env       # CLOUDFLARE_API_TOKEN, CLOUDFLARE_ACCOUNT_ID
#
#   ruby tool/course_audio_cdn.rb status            # what is live, per language
#   ruby tool/course_audio_cdn.rb push kannada      # create if needed, upload what changed
#   ruby tool/course_audio_cdn.rb verify kannada    # fetch the index and a sample, check them
#   ruby tool/course_audio_cdn.rb pull              # download recordings this checkout lacks
#
# What the site holds, at https://course-audio-<code>.pages.dev/:
#   <fingerprint>.mp3   one line; the name changes whenever the recording does,
#                       so browsers may keep it for a year
#   index.json          { "files": { romanized line: file } }, which the app reads
#
# A deployment is the whole site, so a push first pulls anything the ledger
# lists but this checkout lacks, and refuses to go ahead if it still cannot:
# pushing an incomplete folder would delete those files from the live site.

require 'fileutils'
require 'json'
require 'net/http'
require 'tmpdir'
require 'uri'
require_relative 'lib/cloudflare_pages'
require_relative 'lib/course_audio'

# Pages applies every rule that matches a path, so without the `!` line the
# index got both Cache-Control headers joined into one, and browsers obey the
# first max-age: a year (course audio) or a day (stories) instead of five
# minutes. `! Cache-Control` drops the inherited one first.
HEADERS = <<~HEADERS
  /*
    Access-Control-Allow-Origin: *
    Cache-Control: public, max-age=31536000, immutable
    X-Content-Type-Options: nosniff
  /index.json
    ! Cache-Control
    Cache-Control: public, max-age=300, stale-while-revalidate=86400
HEADERS

def expected(language) = CourseAudio.recordings(language).values.uniq.sort

def missing(language)
  expected(language).reject { |file| File.exist?(File.join(CourseAudio.audio_dir(language), file)) }
end

def site(project) = "https://#{project['subdomain'] || "#{project['name']}.pages.dev"}/"

def fetch(url)
  uri = URI(url)
  Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 10, read_timeout: 30) do |http|
    http.request(Net::HTTP::Get.new(uri))
  end
end

# Hard-links the recordings into a fresh folder with the index and headers.
def stage(language)
  Dir.mktmpdir("course-audio-#{language}-") do |dir|
    expected(language).each do |file|
      source = File.join(CourseAudio.audio_dir(language), file)
      begin
        File.link(source, File.join(dir, file))
      rescue SystemCallError
        FileUtils.cp(source, File.join(dir, file))
      end
    end
    File.write(File.join(dir, 'index.json'), JSON.generate(CourseAudio.index(language)))
    File.write(File.join(dir, '_headers'), HEADERS)
    yield dir
  end
end

def status(pages, languages)
  live = pages.projects
  languages.each do |language|
    name = CourseAudio.project_name(language)
    puts "#{language}  #{name}"
    puts "    ledger  #{expected(language).size} recordings, #{missing(language).size} missing from this checkout"
    project = live[name]
    next puts("    live    not created yet: ruby tool/course_audio_cdn.rb push #{language}") unless project

    deployment = pages.latest_deployment(name)
    puts "    live    #{site(project)}  (last push #{deployment ? deployment['created_on'] : 'never'})"
  end
end

def pull(pages, languages)
  live = pages.projects
  languages.all? do |language|
    gap = missing(language)
    next true if gap.empty?

    project = live[CourseAudio.project_name(language)]
    unless project
      warn "#{language}: #{gap.size} files missing and no live site to pull them from"
      next false
    end
    puts "#{language}: pulling #{gap.size} files from #{site(project)}"
    FileUtils.mkdir_p(CourseAudio.audio_dir(language))
    failed = gap.reject do |file|
      res = fetch("#{site(project)}#{file}") rescue nil
      res&.code == '200' && File.binwrite(File.join(CourseAudio.audio_dir(language), file), res.body)
    end
    failed.first(10).each { |file| warn "    not on the live site either: #{file}" }
    failed.empty?
  end
end

def verify(pages, languages)
  live = pages.projects
  languages.all? do |language|
    project = live[CourseAudio.project_name(language)] or next(warn("#{language}: no project yet") || false)
    base = site(project)
    index = fetch("#{base}index.json")
    problems = []
    problems << "index.json HTTP #{index.code}" unless index.code == '200'
    problems << 'index.json has no CORS header' unless index['access-control-allow-origin'] == '*'
    if index.code == '200' && JSON.parse(index.body) != CourseAudio.index(language)
      problems << 'live index differs from the ledger'
    end
    expected(language).sample(6, random: Random.new(language.sum)).each do |file|
      res = fetch("#{base}#{file}")
      problems << "#{file}: HTTP #{res.code}" unless res.code == '200'
      problems << "#{file}: type #{res['content-type']}" unless res['content-type'].to_s.start_with?('audio/mpeg')
    end
    puts "#{language}: #{problems.empty? ? 'ok' : problems.join('; ')}  #{base}"
    problems.empty?
  end
end

def push(pages, languages)
  pushed = languages.select do |language|
    if expected(language).empty?
      warn "#{language}: nothing recorded, skipped"
      next false
    end
    unless missing(language).empty? || pull(pages, [language])
      abort "#{language}: not pushing: this checkout lacks recordings the live site has, " \
            'and a push would delete them. Re-record them, or drop them from the ledger.'
    end
    project = pages.ensure_project(CourseAudio.project_name(language))
    puts "#{language}: pushing #{expected(language).size} recordings to #{site(project)}"
    stage(language) do |dir|
      pages.deploy(project['name'], dir, message: "course audio #{Time.now.strftime('%Y-%m-%d %H:%M')}")
    end
    true
  end
  verify(pages, pushed)
end

command, *languages = ARGV
languages = CourseAudio.languages if languages.empty?
languages.each { |language| CourseAudio.language!(language) }
abort 'usage: ruby tool/course_audio_cdn.rb status|push|pull|verify [language...]' unless
  %w[status push pull verify].include?(command)

begin
  pages = CloudflarePages.from_env
rescue CloudflarePages::Error => e
  abort "#{e.message}. Source ~/.katha/cloudflare.env first."
end

case command
when 'status' then status(pages, languages)
when 'pull' then exit(pull(pages, languages) ? 0 : 1)
when 'verify' then exit(verify(pages, languages) ? 0 : 1)
when 'push'
  ok = push(pages, languages)
  exit(ok ? 0 : 1)
end
