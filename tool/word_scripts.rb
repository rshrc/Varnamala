# frozen_string_literal: true

# Export the script hints: each word a learner meets, in its own script, by its
# romanized spelling.
#
#   ruby tool/word_scripts.rb            write assets/courses/<language>/word_scripts.json
#   ruby tool/word_scripts.rb --report   also list the lesson words left out, and why
#
# Three sources, in order of trust:
#
# 1. First words and picture practice: `words.yaml` and `pictures.yaml`,
#    written word by word.
# 2. A drafted language's word list, `lexicon/words.yaml`.
# 3. Lesson words, read off the recorder's sentence scripts
#    (`course_audio/<language>/<course>.yaml`). A sentence whose romanized text
#    and script have the same number of words is lined up word for word. A
#    word kept is one whose sentences mostly agree on how it is written (four
#    in five), because a romanized spelling can stand for two words: Kannada
#    *bele* is both ಬೇಳೆ (lentils) and ಬೆಲೆ (price).
#
# Match Madness shows these on its word tiles, and the device voice reads them
# when a word has no recording.
require 'json'
require 'yaml'

AGREEMENT = 0.8
REPORT = ARGV.include?('--report')

# The same trim as normalizeWord in lib/core/text_normalization.dart.
def normalize(token)
  token.downcase.gsub(/\A[^\p{L}\p{M}\p{N}]+/, '').gsub(/[^\p{L}\p{M}\p{N}]+\z/, '')
end

def lesson_words(folder)
  votes = Hash.new { |hash, word| hash[word] = Hash.new(0) }
  Dir.glob("#{folder}/*.yaml").each do |path|
    next if %w[words pictures alphabet recordings].include?(File.basename(path, '.yaml'))

    (YAML.safe_load_file(path) || {}).each do |roman, script|
      romans = roman.split.map { |token| normalize(token) }
      scripts = script.split.map { |token| normalize(token) }
      next unless romans.length == scripts.length

      romans.zip(scripts).each do |word, written|
        votes[word][written] += 1 unless word.empty? || written.empty?
      end
    end
  end
  votes
end

def agreed(votes)
  kept = {}
  doubtful = {}
  votes.each do |word, spellings|
    written, count = spellings.max_by { |_, seen| seen }
    if count >= AGREEMENT * spellings.values.sum
      kept[word] = written
    else
      doubtful[word] = spellings
    end
  end
  [kept, doubtful]
end

Dir.glob('course_audio/*/words.yaml').each do |source|
  language = File.basename(File.dirname(source))
  folder = "assets/courses/#{language}"
  words = JSON.parse(File.read("#{folder}/words.json")).fetch('levels')
              .flat_map { |level| level.fetch('words') }.map { |item| item.fetch('word') }
  scripts = YAML.safe_load(File.read(source)).slice(*words)
  practice = File.join(File.dirname(source), 'pictures.yaml')
  scripts.merge!(YAML.safe_load_file(practice)) if File.exist?(practice)

  # A drafted language's word list (tool/draft_script.rb) is written word by
  # word too, and covers words only ever seen in a reply option.
  lexicon = File.join(File.dirname(source), 'lexicon', 'words.yaml')
  if File.exist?(lexicon)
    listed = (YAML.safe_load_file(lexicon) || {}).reject { |roman, _| roman.include?(' ') }
    scripts.merge!(listed.transform_keys { |roman| normalize(roman) }.reject { |word, _| scripts.key?(word) })
  end

  # Hand-written entries win: a lesson word adds itself only where First words
  # and the word list have nothing to say about it.
  kept, doubtful = agreed(lesson_words(File.dirname(source)))
  added = kept.reject { |word, _| scripts.key?(word) }
  scripts.merge!(added.sort.to_h)

  File.write("#{folder}/word_scripts.json", JSON.pretty_generate(scripts) + "\n")
  puts "#{language}: #{scripts.length} words (#{added.length} from lessons, #{doubtful.length} left out)"
  next unless REPORT

  doubtful.sort.each do |word, spellings|
    puts "  #{word}: #{spellings.map { |written, seen| "#{written} x#{seen}" }.join(', ')}"
  end
end
