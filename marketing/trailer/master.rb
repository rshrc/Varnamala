# Masters the rendered trailer: two-pass loudness to -14 LUFS, true peak -1,
# video copied untouched, then into media/.
#
#   ruby marketing/trailer/master.rb v0.2     # -> media/varnamala-trailer-v0.2.mp4
require 'json'
require 'fileutils'

HERE = __dir__
RAW = File.join(HERE, 'out', 'trailer-raw.mp4')
VERSION = ARGV[0] || abort('usage: master.rb <version>, e.g. v0.2')
OUT = File.join(HERE, "../../media/varnamala-trailer-#{VERSION}.mp4")
TARGET = 'I=-14:TP=-1:LRA=11'

measure = IO.popen(['ffmpeg', '-hide_banner', '-i', RAW, '-af', "loudnorm=#{TARGET}:print_format=json",
                    '-f', 'null', '-'], err: %i[child out], &:read)
m = JSON.parse(measure[/\{[^{}]*"input_i"[^{}]*\}/m])
filter = "loudnorm=#{TARGET}:measured_I=#{m['input_i']}:measured_TP=#{m['input_tp']}:" \
         "measured_LRA=#{m['input_lra']}:measured_thresh=#{m['input_thresh']}:" \
         "offset=#{m['target_offset']}:linear=true"
ok = system('ffmpeg', '-v', 'error', '-y', '-i', RAW, '-c:v', 'copy', '-af', filter,
            '-ar', '48000', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', OUT)
abort 'ffmpeg failed' unless ok

check = IO.popen(['ffmpeg', '-hide_banner', '-i', OUT, '-af', 'ebur128=peak=true', '-f', 'null', '-'],
                 err: %i[child out], &:read)
summary = check[/Summary:.*/m]
puts "#{File.expand_path(OUT)}"
puts summary.lines.grep(/I:|Peak:|LRA:/).map(&:strip).join("\n")
