# frozen_string_literal: true

# Export the script hints for First words and optional picture practice.
require 'json'
require 'yaml'

Dir.glob('course_audio/*/words.yaml').each do |source|
  language = File.basename(File.dirname(source))
  folder = "assets/courses/#{language}"
  words = JSON.parse(File.read("#{folder}/words.json")).fetch('levels')
              .flat_map { |level| level.fetch('words') }.map { |item| item.fetch('word') }
  scripts = YAML.safe_load(File.read(source)).slice(*words)
  practice = File.join(File.dirname(source), 'pictures.yaml')
  scripts.merge!(YAML.safe_load_file(practice)) if File.exist?(practice)
  File.write("#{folder}/word_scripts.json", JSON.pretty_generate(scripts) + "\n")
end
