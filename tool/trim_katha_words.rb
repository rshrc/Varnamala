#!/usr/bin/env ruby
# frozen_string_literal: true

# Cuts the silence ElevenLabs leaves after each Katha word recording, so a
# tapped word lets the story carry on as soon as it has been said.
#
#   ruby tool/trim_katha_words.rb             # kn and hi
#   ruby tool/trim_katha_words.rb kn --dry-run
#
# Safe to run again: a word already trimmed is left alone. New words are
# trimmed as they are recorded (tool/render_katha_audio.rb); push afterwards
# with ruby tool/katha_cdn.rb push.

require_relative 'lib/audio_tail'
require_relative 'lib/katha_story'

dry = ARGV.delete('--dry-run')
langs = ARGV.empty? ? KathaStory::Voices.load('dev-in-the-city').languages : ARGV
langs.each do |lang|
  dir = File.join(KathaStory::OUTPUT, 'dev-in-the-city', 'audio', lang, 'words')
  files = Dir[File.join(dir, '*.mp3')]
  removed = []
  files.each do |path|
    if dry
      length, speech_end = AudioTail.measure(path)
      next warn("  #{File.basename(path)}: unreadable, left alone") unless length

      tail = length - speech_end - AudioTail::KEEP
      removed << tail if tail >= AudioTail::WORTH_CUTTING
    else
      cut = AudioTail.trim!(path)
      removed << cut if cut.positive?
    end
  end
  average = removed.empty? ? 0 : removed.sum / removed.size
  puts format('%s: %d of %d words %s, %.2fs of silence each on average',
              lang, removed.size, files.size, dry ? 'would be trimmed' : 'trimmed', average)
end
