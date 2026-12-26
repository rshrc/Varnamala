# frozen_string_literal: true

# Mixes the ad's soundtrack from build/cues.json (written by render.js) and
# puts it under build/video.mp4, giving build/varnamala-ad.mp4.
#
#   ruby marketing/ad/mix.rb
#
# The music is ducked under the story's dialogue; every other sound starts
# on the frame its cue names. Loudness is set for YouTube: -14 LUFS.
require 'json'

HERE = __dir__
ROOT = File.expand_path('../..', HERE)
BUILD = File.join(HERE, 'build')
spec = JSON.parse(File.read(File.join(BUILD, 'cues.json')))
total = spec['duration']

inputs = []
filters = []
labels = []

# The music bed, ducked smoothly (0.15 s ramps) where the story speaks.
music = spec['music']
volume = music['duck'].map do |from, to, level|
  ramp_in = "clip((t-#{from})/0.15,0,1)"
  ramp_out = "clip((#{to}-t)/0.25,0,1)"
  "(1-(1-#{level})*min(#{ramp_in},#{ramp_out}))"
end.join('*')
inputs << File.join(ROOT, music['file'])
filters << "[0:a]aresample=48000,volume=#{music['gain']},volume='#{volume}':eval=frame[m]"
labels << '[m]'

spec['cues'].each_with_index do |cue, i|
  n = i + 1
  inputs << File.join(ROOT, cue['file'])
  chain = ["[#{n}:a]aresample=48000", 'aformat=channel_layouts=stereo']
  chain << "atrim=start=#{cue['from']}:duration=#{cue['length']}" << 'asetpts=PTS-STARTPTS' if cue['from']
  # A take cut mid-word would click: fade its edges.
  chain << "afade=t=in:d=0.02,afade=t=out:st=#{[cue['length'] - 0.08, 0].max}:d=0.08" if cue['length']
  ms = (cue['t'] * 1000).round
  chain << "volume=#{cue['gain']}" << "adelay=#{ms}|#{ms}"
  filters << "#{chain.join(',')}[c#{n}]"
  labels << "[c#{n}]"
end

missing = inputs.reject { File.exist?(_1) }
abort "missing sounds:\n#{missing.join("\n")}" unless missing.empty?

filters << "#{labels.join}amix=inputs=#{labels.size}:normalize=0:dropout_transition=0," \
           "apad=whole_dur=#{total},atrim=duration=#{total}," \
           'alimiter=limit=0.89:attack=2:release=60,' \
           'loudnorm=I=-14:TP=-1.5:LRA=9[out]'

soundtrack = File.join(BUILD, 'soundtrack.wav')
args = ['ffmpeg', '-v', 'error', '-y']
inputs.each { args.push('-i', _1) }
args.push('-filter_complex', filters.join(';'), '-map', '[out]', '-ar', '48000', '-ac', '2', soundtrack)
system(*args) or abort 'mix failed'

video = File.join(BUILD, 'video.mp4')
out = File.join(BUILD, 'varnamala-ad.mp4')
system('ffmpeg', '-v', 'error', '-y', '-i', video, '-i', soundtrack, '-map', '0:v', '-map', '1:a',
       '-c:v', 'copy', '-c:a', 'aac', '-b:a', '256k', '-shortest', '-movflags', '+faststart',
       '-metadata', 'title=Varnamala: learn languages for free', out) or abort 'mux failed'
puts out
