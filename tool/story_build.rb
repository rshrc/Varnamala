#!/usr/bin/env ruby
# frozen_string_literal: true

# Compiles stories from the YAML people edit (stories/<series>/) into
# the compact JSON the app loads (assets/stories/<series>/). The JSON is not
# in git: run this after editing a story, and before building the app.
#
#   ruby tool/story_build.rb                  # every series, every episode
#   ruby tool/story_build.rb s2e03 s2e04      # just these
#   ruby tool/story_build.rb --check          # exit 1 if the JSON is out of date
#
# Writes only files whose content changed. Format: stories/README.md

require_relative 'lib/stories'

check = ARGV.delete('--check')
only = ARGV.empty? ? nil : ARGV
warnings = []
stale = []
begin
  Stories.series_list.each do |series|
    episodes = only ? only & Stories.episodes(series) : nil
    next if episodes&.empty?

    stale.concat(Stories.build(series, episodes, check: check, warnings: warnings))
  end
rescue Stories::Error => e
  abort "story_build: #{e.message}"
end
unknown = only ? only - Stories.series_list.flat_map { |s| Stories.episodes(s) } : []
abort "story_build: no episode #{unknown.join(', ')} in stories/" unless unknown.empty?

warnings.each { |w| warn "  warn #{w}" }
relative = stale.map { |p| p.sub("#{Stories::ROOT}/", '') }
if check
  if relative.empty?
    puts 'Story JSON is up to date.'
  else
    warn "#{relative.size} story files out of date; run ruby tool/story_build.rb:"
    relative.first(10).each { |p| warn "  #{p}" }
    exit 1
  end
else
  puts relative.empty? ? 'Story JSON already up to date.' : "wrote #{relative.size} files"
end
