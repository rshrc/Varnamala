# Drafts a language's native script for the recorder from a word list, so a
# language is scripted once per word instead of once per sentence.
#
#   ruby tool/draft_script.rb missing nepali      words the lexicon lacks, most used first
#   ruby tool/draft_script.rb build nepali        write course_audio/nepali/<course>.yaml
#   ruby tool/draft_script.rb try nepali 'Ma Pokhara ma baschu.'   draft one line
#
# The lexicon is `course_audio/<language>/lexicon/words.yaml`: one romanized
# word (or a phrase, for words whose spelling depends on their neighbours,
# like Urdu's "hai ki" -> "ہے کہ") per line, then how it is written. It sits
# in a subfolder so the recorder never mistakes it for spoken lines.
#
# `build` never overwrites a line already in a course file: a sentence fixed
# by hand stays fixed. Delete a line to have it drafted again.

require 'json'
require 'yaml'
require_relative 'lib/course_audio'

# Full stops, commas and question marks as each script writes them.
PUNCTUATION = {
  'urdu' => { '.' => '۔', ',' => '،', '?' => '؟' },
  'nepali' => { '.' => '।' },
  'assamese' => { '.' => '।' },
  'hindi' => { '.' => '।' }
}.freeze

# Case endings written joined to the word before them (घरमा, रामको,
# तपाईंलाई), and how each is written once joined.
GLUED = {
  'nepali' => {
    'ko' => 'को', 'ka' => 'का', 'lai' => 'लाई', 'le' => 'ले', 'ma' => 'मा', 'mai' => 'मै',
    'bata' => 'बाट', 'dekhi' => 'देखि', 'sanga' => 'सँग', 'samma' => 'सम्म', 'tira' => 'तिर',
    'bhanda' => 'भन्दा', 'haru' => 'हरू'
  },
  # The Assamese courses write articles and case endings apart (phul tu,
  # ghor ot); the script joins them (ফুলটো, ঘৰত). "loi" is left apart: it is
  # as often the verb (পৰিয়ালক লৈ আহক) as the ending.
  'assamese' => {
    'tu' => 'টো', 'ot' => 'ত', 'tut' => 'টোত', 'tot' => 'টোত', 'tote' => 'টোতে',
    'tur' => 'টোৰ', 'ta' => 'টা', 'khon' => 'খন', 'bur' => 'বোৰ'
  }
}.freeze

# Nepali "ma" is also "I" (म): at the start of a clause, after another "ma"
# (बेलामा म), and after these words.
NEPALI_I_AFTER = %w[
  ra tara ani ki bhane kinabhane kinaki tesaile tyasaile hijo aaja aja bholi aile aba
  yadi ta ni hajur ho hoina sadhai pahile pachi ajhai pheri feri asti parsi ekdam
  dhanyabad dhanyabaad thik huncha hunchha cha chha hai ma namaste pani bistarai
].freeze

# "ko" is "who" before the verb "to be", and stays a word of its own.
NEPALI_WHO_BEFORE = %w[ho hunuhuncha hunuhunchha hun hau cha chha].freeze

def lexicon_path(language) = File.join(CourseAudio::DIR, language, 'lexicon', 'words.yaml')

def lexicon(language)
  path = lexicon_path(language)
  raw = File.exist?(path) ? (YAML.load_file(path) || {}) : {}
  raw.to_h { |roman, native| [roman.to_s.downcase.strip, native.to_s.strip] }
end

def tokens_of(text) = text.scan(/[[:alpha:]][[:alpha:]'\-]*/).map(&:downcase)

# Every text a learner meets in the language: spoken lines and reply options.
def texts(language)
  Dir[File.join(CourseAudio::COURSES, language, '*.json')].flat_map do |file|
    next [] if %w[manifest dictionary notes word_scripts].include?(File.basename(file, '.json'))

    JSON.parse(File.read(file)).fetch('levels').flat_map do |level|
      Array(level['words']).map { |w| w['word'] } +
        Array(level['questions']).flat_map do |q|
          # A translate question's options are English.
          [q['sentence'], *(q['type'] == 'translate' ? [] : Array(q['options']))]
        end
    end
  end.compact.map { |t| t.gsub('{name}', '') }
end

def write_missing(language)
  known = lexicon(language)
  counts = texts(language).flat_map { |t| tokens_of(t) }.tally
  missing = counts.reject { |word, _| known.key?(word) }.sort_by { |word, n| [-n, word] }
  puts "#{language}: #{counts.size} words, #{missing.size} without script"
  missing.each { |word, n| puts "#{word}\t#{n}" }
end

# [text] in script: the longest lexicon phrase at each point, case endings
# joined where the script joins them, punctuation turned into the script's
# own. Returns nil, and the gaps, if a word is missing.
def draft(text, known, language)
  longest = known.keys.map { |k| k.count(' ') + 1 }.max || 1
  glued = GLUED.fetch(language, {})
  out = +''
  gaps = []
  previous = nil # the last word drafted; nil at the start of a clause
  rest = text.strip
  until rest.empty?
    if (m = rest.match(/\A[[:alpha:]][[:alpha:]'\-]*/))
      words = rest.scan(/\G[[:alpha:]][[:alpha:]'\-]*(?:\s+|(?=[^[:alpha:]])|\z)/).first(longest)
      hit = longest.downto(1).lazy.filter_map do |n|
        next if words.size < n

        phrase = words.first(n).join.strip
        key = phrase.downcase.gsub(/\s+/, ' ')
        [phrase, known[key], n] if known.key?(key)
      end.first
      word = m[0].downcase
      following = words[1]&.strip&.downcase
      if hit && hit[2] == 1 && glued.key?(word) && previous && out.end_with?(' ') &&
         !(word == 'ma' && NEPALI_I_AFTER.include?(previous)) &&
         !(word == 'ko' && NEPALI_WHO_BEFORE.include?(following))
        out.chomp!(' ')
        out << glued[word]
        previous = word
      elsif hit
        out << hit[1]
        previous = hit[0].downcase.split.last
      else
        gaps << word
        out << m[0]
        previous = word
      end
      rest = rest[(hit ? hit[0] : m[0]).length..]
    else
      char = rest[0]
      previous = nil if char.match?(/[.,?!;:]/)
      out << (PUNCTUATION.fetch(language, {})[char] || char)
      rest = rest[1..]
    end
  end
  out = out.gsub(/\s+/, ' ').strip
  out = nepali_we(out, text) if language == 'nepali'
  [gaps.empty? ? out : nil, gaps]
end

# Romanized Nepali writes "janchau" for both तिमी जान्छौ (you go) and हामी
# जान्छौं (we go). With हामी as the subject, the verb takes the nasal.
def nepali_we(script, roman)
  words = tokens_of(roman)
  return script unless (words & %w[hami hamile]).any? && (words & %w[timi timile]).empty?

  script.gsub(/(छौ|थियौ|यौ)(?=[\s।?,!]|\z)/, "\\1ं")
end

def build(language)
  known = lexicon(language)
  spoken = CourseAudio.spoken(language)
  gaps = Hash.new(0)
  by_course = spoken.reject { |_, course| course == 'alphabet' }.group_by { |_, course| course }
  by_course.each do |course, lines|
    path = File.join(CourseAudio::DIR, language, "#{course}.yaml")
    existing = File.exist?(path) ? (YAML.load_file(path) || {}) : {}
    added = 0
    rows = lines.map(&:first).filter_map do |roman|
      next [roman, existing[roman]] if existing.key?(roman)

      native, missing = draft(roman, known, language)
      missing.each { |g| gaps[g] += 1 }
      next unless native

      added += 1
      [roman, native]
    end
    next if rows.empty?

    name = course == 'words' ? 'First words' : course.capitalize
    header = "# #{name} in #{language.capitalize} script, for the recorder (tool/render_course_audio.rb)\n" \
             "# and the script hints. Drafted by tool/draft_script.rb from lexicon/words.yaml;\n" \
             "# a line edited here by hand is kept when the draft is rebuilt.\n"
    body = rows.map { |roman, native| "#{roman.to_json}: #{native.to_json}\n" }.join
    File.write(path, header + body)
    puts "#{course}: #{rows.size} lines (#{added} drafted)"
  end
  puts "#{gaps.size} words still missing: #{gaps.sort_by { -_2 }.first(20).map(&:first).join(' ')}" unless gaps.empty?
end

command, language, *lines = ARGV
abort 'usage: ruby tool/draft_script.rb missing|build|try LANGUAGE [LINE...]' unless %w[missing build try].include?(command) && language
case command
when 'missing' then write_missing(language)
when 'build' then CourseAudio.language!(language) && build(language)
when 'try' then lines.each { |line| puts draft(line, lexicon(language), language).inspect }
end
