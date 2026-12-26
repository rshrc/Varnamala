# frozen_string_literal: true

# Generates the music and sound effects listed in a sounds file: the ad's
# sounds.yaml by default, or another named by SOUNDS=path (its `out:` says
# where the files go, relative to it). Skips anything already generated unless
# it is named on the command line.
require 'yaml'
require 'fileutils'
require_relative '../../tool/lib/eleven_labs'

SPEC = File.expand_path(ENV['SOUNDS'] || File.join(__dir__, 'sounds.yaml'))
spec = YAML.load_file(SPEC)
OUT = File.expand_path(spec['out'] || 'build/sounds', File.dirname(SPEC))
FileUtils.mkdir_p(OUT)
wanted = ARGV

def save(name, response)
  path = File.join(OUT, name)
  File.binwrite(path, response.body)
  puts "#{name}: #{response.body.bytesize / 1024} KB"
end

def needed?(file, name, wanted)
  wanted.include?(name) || (wanted.empty? && !File.exist?(File.join(OUT, file)))
end

music = spec['music']
if needed?(music['file'], 'music', wanted)
  plan = {
    positive_global_styles: music['styles'],
    negative_global_styles: music['avoid'],
    sections: music['sections'].map do |s|
      { section_name: s['name'], positive_local_styles: s['styles'],
        negative_local_styles: s['avoid'], duration_ms: s['ms'], lines: [] }
    end
  }
  save(music['file'], ElevenLabs.request(:post, '/v1/music',
                                         query: { output_format: 'mp3_44100_192' },
                                         body: { composition_plan: plan, model_id: 'music_v1' }))
end

spec['effects'].each do |name, effect|
  file = "#{name}.mp3"
  next unless needed?(file, name, wanted)

  save(file, ElevenLabs.request(:post, '/v1/sound-generation',
                                query: { output_format: 'mp3_44100_192' },
                                body: { text: effect['text'], duration_seconds: effect['seconds'],
                                        prompt_influence: 0.6 }))
end
