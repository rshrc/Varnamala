# frozen_string_literal: true

require 'digest'
require 'json'
require 'yaml'

# Recorded lesson audio: what the courses say aloud, how each line is written
# in its own script, and which recordings exist. Read by
# tool/render_course_audio.rb (records) and tool/course_audio_cdn.rb (serves).
#
#   course_audio/
#     voices.yaml               model, settings, and each language's voice
#     <language>/
#       <course>.yaml           romanized line -> native script, by hand
#       recordings.yaml         romanized line -> its MP3, by the recorder
#       audio/                  the MP3s (not in git: they live on Cloudflare)
#
# Lesson text is romanized, and a voice handed "neeru" reads it with English
# vowels. So each line the app speaks is written out in its own script here,
# and that is what gets recorded. The app never sees the script: it looks a
# line up by its romanized text, exactly as the course shows it.
module CourseAudio
  ROOT = File.expand_path('../..', __dir__)
  DIR = File.join(ROOT, 'course_audio')
  COURSES = File.join(ROOT, 'assets', 'courses')

  # Lines the app fills in per learner can never be recorded ahead.
  PERSONAL = /\{\w+\}/

  # Sentence-final marks, after which a word needs no full stop of its own.
  FINAL = /[.!?।॥۔؟]\z/

  module_function

  # The lookup key, which lib/courses/course_audio/course_audio_site.dart
  # must compute identically: trimmed, inner whitespace collapsed.
  def key(text) = text.to_s.strip.gsub(/\s+/, ' ')

  def voices = @voices ||= YAML.load_file(File.join(DIR, 'voices.yaml'))

  def languages = voices.fetch('languages').keys

  def language!(name)
    voices.fetch('languages')[name] or abort "#{name}: not in course_audio/voices.yaml"
  end

  def code(language) = language!(language).fetch('code')

  def project_name(language) = "course-audio-#{code(language)}"

  def audio_dir(language) = File.join(DIR, language, 'audio')

  # Course ids in the order the path shows them.
  def courses(language)
    manifest = JSON.parse(File.read(File.join(COURSES, language, 'manifest.json')))
    manifest.fetch('courses').map { |c| c.fetch('id') }
            .select { |id| File.exist?(File.join(COURSES, language, "#{id}.json")) }
  end

  # The letters the app teaches, in its own order, from the alphabet table in
  # lib/courses/alphabets/<language>.dart (`<language>Sounds`): what Letter
  # Match and letter practice show. Empty for a language with no table.
  def letters(language) = letter_names(language).keys

  # Each letter with what the table says it sounds like ('Ñ' => 'eñe').
  def letter_names(language)
    path = File.join(ROOT, 'lib', 'courses', 'alphabets', "#{language}.dart")
    return {} unless File.exist?(path)

    source = File.read(path)
    table = source[/#{language}Sounds\s*=\s*\{(.*?)\};/m, 1] or return {}
    # A table may spread others (`...urduVowels`): take their letters first.
    table = table.gsub(/\.\.\.(\w+)/) { source[/#{Regexp.last_match(1)}\s*=\s*\{(.*?)\};/m, 1].to_s }
    table.scan(/'([^']+)'\s*:\s*'([^']*)'/).each_with_object({}) do |(letter, name), all|
      all[key(letter)] ||= name
    end
  end

  # A language written in its own spelling (`spelling: own` on its row:
  # Spanish, Italian, German) needs no transcription: each line is its own
  # script, and a letter is said by its name. A YAML file can still override
  # a line, to steer a word the voice gets wrong.
  def own_spelling?(language) = language!(language)['spelling'] == 'own'

  # Every line the lessons read aloud, as { key => course }: each word of
  # First words, each question's sentence, and each letter of the alphabet
  # (course "alphabet", script in alphabet.yaml). A line in several courses
  # belongs to the first.
  def spoken(language)
    lines = letters(language).to_h { |letter| [letter, 'alphabet'] }
    courses(language).each do |course|
      data = JSON.parse(File.read(File.join(COURSES, language, "#{course}.json")))
      data.fetch('levels').each do |level|
        texts = Array(level['words']).map { |w| w['word'] } +
                Array(level['questions']).map { |q| q['sentence'] }
        texts.compact.map { |t| key(t) }.each do |text|
          next if text.empty? || text.match?(PERSONAL)

          lines[text] ||= course
        end
      end
    end
    lines
  end

  # How each line is written, merged across the language's course files.
  def script(language)
    written = {}
    if own_spelling?(language)
      spoken(language).each_key { |line| written[line] = line }
      letter_names(language).each { |letter, name| written[letter] = name }
    end
    Dir[File.join(DIR, language, '*.yaml')].reject { |f| File.basename(f) == 'recordings.yaml' }
                                           .sort.each_with_object(written) do |file, all|
      (YAML.load_file(file) || {}).each { |roman, native| all[key(roman)] = native.to_s.strip }
    end
  end

  # Characters a line in [language]'s script may use besides the script
  # itself: spacing, digits, punctuation.
  def foreign_characters(language, native)
    first, last = language!(language).fetch('block').split('-').map { |hex| hex.to_i(16) }
    native.each_char.reject do |c|
      c.ord.between?(first, last) || c.match?(/[\s\d.,!?;:'"()\-–—…₹%‌‍।॥]/)
    end.uniq
  end

  # What is sent to ElevenLabs: the script, with a full stop after a lone
  # word so it is said as a word and not trailed off.
  def utterance(native) = native.match?(FINAL) ? native : "#{native}."

  # The model and settings a line is recorded with. Letters use the top-level
  # ones; lesson lines use `lessons:` when voices.yaml has it. A bare letter is
  # the hardest thing to send a voice and costs almost nothing, so it keeps the
  # stronger model while the long lines go to a cheaper one.
def model_for(course, language = nil)
  lessons = voices['lessons']
  return lessons if lessons && course != 'alphabet'

  # A language the default model cannot speak (Odia: v4 only) names its own
  # model for letters, as `alphabet: { model:, settings: }` on its row.
  (language && voices.dig('languages', language, 'alphabet')) || voices
end

  # Names the recording: the same text, voice, model and settings make the
  # same file, so a changed script or voice makes a new one, and a browser can
  # keep a file forever.
  def fingerprint(language, native, course)
    m = model_for(course, language)
    Digest::SHA1.hexdigest(JSON.generate([utterance(native), language!(language).fetch('voice'),
                                          m.fetch('model'), voices.fetch('output_format'),
                                          m.fetch('settings')]))[0, 12]
  end

  def file_for(language, native, course) = "#{fingerprint(language, native, course)}.mp3"

  # ------------------------------------------------------------ the ledger

  def ledger_path(language) = File.join(DIR, language, 'recordings.yaml')

  # { key => file } for every line recorded.
  def recordings(language)
    path = ledger_path(language)
    File.exist?(path) ? (YAML.load_file(path) || {}) : {}
  end

  LEDGER_HEADER = <<~YAML
    # Written by tool/render_course_audio.rb; do not edit. Each recorded lesson
    # line, and its file on the language's Cloudflare site (tool/course_audio_cdn.rb).
  YAML

  def save_recordings(language, ledger)
    lines = ledger.sort.map { |roman, file| "#{JSON.generate(roman)}: #{JSON.generate(file)}" }
    File.write(ledger_path(language), LEDGER_HEADER + lines.join("\n") + "\n")
  end

  # What the app downloads: { "files" => { key => file } }.
  def index(language) = { 'files' => recordings(language).sort.to_h }
end
