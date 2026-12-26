# frozen_string_literal: true

require 'fileutils'
require 'open3'

# ElevenLabs pads a short recording with silence: a one-word story recording
# can run 2.7 s for one second of speech. A tapped word pauses the story
# until it ends, so the padding is dead air before the story carries on.
#
# Cut at the end of the speech, on the MP3's own frame boundaries (-c copy),
# so nothing is re-encoded and the audio loses nothing.
module AudioTail
  # Quieter than this counts as silence; must last at least MIN_GAP.
  NOISE = '-35dB'
  MIN_GAP = 0.05
  # Silence kept after the last sound, so the word does not end abruptly.
  KEEP = 0.06
  # A tail shorter than this is left alone: there is nothing worth cutting.
  WORTH_CUTTING = 0.12
  # ElevenLabs sometimes ends a file with a click: a blip of sound after a
  # long silence. A last sound this short, after at least CLICK_GAP of
  # silence, is that artifact rather than speech, and is cut with the tail.
  CLICK = 0.1
  CLICK_GAP = 0.3

  module_function

  # [length, where the speech ends], in seconds. The speech ends where the
  # final silence starts, if the recording ends in silence.
  def measure(path)
    _, log, = Open3.capture3('ffmpeg', '-v', 'info', '-i', path, '-af',
                             "silencedetect=noise=#{NOISE}:d=#{MIN_GAP}", '-f', 'null', '-')
    hours, minutes, seconds = log.match(/Duration: (\d+):(\d+):([\d.]+)/)&.captures
    length = hours && ((hours.to_i * 3600) + (minutes.to_i * 60) + seconds.to_f)
    starts = log.scan(/silence_start: ([\d.]+)/).flatten.map(&:to_f)
    ends = log.scan(/silence_end: ([\d.]+)/).flatten.map(&:to_f)
    return [nil, nil] unless length

    # A final silence that runs to the end of the file has no silence_end,
    # or one within an MP3 frame or two of the end (ffmpeg stops counting
    # before the encoder's padding).
    trailing = starts.any? && (ends.size < starts.size || ends.last >= length - 0.1)
    return [length, starts.last] if trailing

    # Sound to the very end: speech, unless it is a click after a long gap.
    click = starts.any? && ends.size == starts.size && length - ends.last < CLICK &&
            ends.last - starts.last >= CLICK_GAP
    [length, click ? starts.last : length]
  end

  # Cuts [path]'s trailing silence in place. Returns the seconds removed (0
  # when there was nothing worth cutting).
  def trim!(path)
    length, speech_end = measure(path)
    return 0 unless length && speech_end.positive? && length - speech_end - KEEP >= WORTH_CUTTING

    cut = path.sub(/\.mp3\z/, '.trim.mp3')
    _, err, status = Open3.capture3('ffmpeg', '-v', 'error', '-y', '-i', path, '-t', format('%.3f', speech_end + KEEP),
                                    '-c', 'copy', cut)
    raise "ffmpeg could not trim #{path}: #{err}" unless status.success?

    FileUtils.mv(cut, path)
    length - (speech_end + KEEP)
  end
end
