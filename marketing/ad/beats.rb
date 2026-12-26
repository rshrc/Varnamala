# frozen_string_literal: true

# Measures the music: loudness per second, and where its beats fall, so the
# scenes can be cut on them. Prints the tempo and the first downbeat.
music = ARGV[0] || File.join(__dir__, 'build', 'sounds', 'music.mp3')
rate = 8000
pcm = IO.popen(['ffmpeg', '-v', 'error', '-i', music, '-ac', '1', '-ar', rate.to_s, '-f', 's16le', '-'], &:read)
samples = pcm.unpack('s<*').map { _1 / 32768.0 }
hop = 80 # 10 ms
energy = samples.each_slice(hop).map { |s| Math.sqrt(s.sum { _1 * _1 } / s.size) }
# Onset strength: how much louder than the moment before.
onset = energy.each_cons(2).map { |a, b| [b - a, 0].max }

puts 'loudness by second (dBFS):'
energy.each_slice(100).with_index do |sec, i|
  rms = Math.sqrt(sec.sum { _1 * _1 } / sec.size)
  db = 20 * Math.log10([rms, 1e-6].max)
  puts format('%3ds %6.1f %s', i, db, '#' * [(db + 40).round, 0].max)
end

# Tempo: the beat period (in 10 ms steps) whose comb best fits the onsets.
best = (40..70).max_by do |period|
  (0...period).map { |phase| (phase...onset.size).step(period).sum { onset[_1] } }.max
end
phase = (0...best).max_by { |p| (p...onset.size).step(best).sum { onset[_1] } }
puts format('tempo %.1f BPM, beat every %.2fs, first beat at %.2fs', 6000.0 / best, best / 100.0, phase / 100.0)
