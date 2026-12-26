# Turns the ad's recorded footage into what the trailer plays.
#
#   ruby marketing/trailer/prepare.rb
#
# The recorder (marketing/ad/capture.js) saves a PNG each time the screen
# changes, with its time in frames.json. Remotion wants video at a constant
# rate, so each clip becomes a 30fps MP4 in public/footage/, beside a small
# JSON of its taps and audio starts. The app sounds the trailer uses are copied
# into public/audio/ alongside. Everything in public/ is generated, not in git.
require 'json'
require 'fileutils'

ROOT = File.expand_path('../..', __dir__)
FOOTAGE = File.join(ROOT, 'marketing/ad/build/footage')
PUBLIC = File.join(__dir__, 'public')
CLIPS = %w[langs path words lesson mistake typed match script story league cards theme].freeze

# App sounds, by the name the trailer asks for.
AUDIO = {
  'correct' => 'assets/sounds/correct.mp3',
  'error' => 'assets/sounds/error_1.mp3',
  'level_up' => 'assets/sounds/level_up_1.mp3',
  'maya_call' => 'assets/sounds/maya_call.mp3',
  'maya_fire' => 'assets/sounds/maya_fire.mp3',
  'maya_league_up' => 'assets/sounds/maya_league_up.mp3',
  'maya_spin' => 'assets/sounds/maya_spin.mp3',
  'maya_xp_spin' => 'assets/sounds/maya_xp_spin.mp3',
  'streak' => 'assets/sounds/streak_1.mp3',
  'tick' => 'marketing/ad/build/sounds/tick.mp3',
  'story_take' => 'assets/stories/dev-in-the-city/audio/kn/takes/s1e01-p2.mp3',
}.freeze

FileUtils.mkdir_p(File.join(PUBLIC, 'footage'))
FileUtils.mkdir_p(File.join(PUBLIC, 'audio'))

CLIPS.each do |clip|
  dir = File.join(FOOTAGE, clip)
  meta = JSON.parse(File.read(File.join(dir, 'frames.json')))
  frames = meta['frames']
  # A still at the end, so the last frame holds rather than vanishing.
  tail = 1.0
  list = File.join(dir, 'concat.txt')
  File.open(list, 'w') do |f|
    frames.each_with_index do |frame, i|
      ends = frames[i + 1] ? frames[i + 1]['t'] : frame['t'] + tail
      f.puts "file '#{File.join(dir, frame['file'])}'"
      f.puts "duration #{format('%.4f', ends - frame['t'])}"
    end
    f.puts "file '#{File.join(dir, frames.last['file'])}'"
  end
  out = File.join(PUBLIC, 'footage', "#{clip}.mp4")
  ok = system('ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', list,
              '-vf', 'fps=30,format=yuv420p', '-c:v', 'libx264', '-crf', '14',
              '-preset', 'slow', '-movflags', '+faststart', out)
  abort "#{clip}: ffmpeg failed" unless ok
  File.write(
    File.join(PUBLIC, 'footage', "#{clip}.json"),
    JSON.pretty_generate(
      'size' => meta['size'],
      'duration' => (frames.last['t'] + tail).round(3),
      'taps' => meta['taps'].map { |t| t.slice('t', 'x', 'y', 'label', 'path').compact },
      # Only the story's recorded take: blob addresses are the reader's audio.
      'plays' => meta['plays'].select { |p| p['src'].start_with?('blob:') }
                              .map { |p| p.slice('t', 'from') },
    ),
  )
  puts "#{clip}: #{frames.size} frames, #{(frames.last['t'] + tail).round(1)}s"
end

AUDIO.each do |name, source|
  FileUtils.cp(File.join(ROOT, source), File.join(PUBLIC, 'audio', "#{name}.mp3"))
end
puts "#{AUDIO.size} app sounds copied"

# Maya, drawn by the app's Rive runtime at 60fps (marketing/ad/maya_frames_test.dart):
# every second frame, for 30.
MAYA = File.join(ROOT, 'marketing/ad/build/maya')
%w[wave idle super_call correct fire match_madness glasses league_up biceps spin xp_spin].each do |action|
  out = File.join(PUBLIC, 'maya', action)
  FileUtils.rm_rf(out)
  FileUtils.mkdir_p(out)
  frames = Dir[File.join(MAYA, action, '*.png')].sort.each_slice(2).map(&:first)
  frames.each_with_index { |src, i| FileUtils.cp(src, File.join(out, format('%03d.png', i))) }
  puts "maya #{action}: #{frames.size} frames"
end
