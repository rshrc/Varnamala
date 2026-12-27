# Course authoring guide

All lesson content lives in `assets/courses/<language>/` as JSON. Nothing about a
course is written in Dart — add a level, fix a translation, or reword a prompt by
editing these files and hot-restarting the app.

```
assets/courses/tamil/
  manifest.json      course order, tree layout, icon + colour for each course
  dictionary.json    romanized word -> English gloss (powers the tap-a-word hint)
  notes.json         Mala's aside beside each course on the map (optional)
  basics.json        one file per course, holding all of its levels
  greetings.json
  ...
```

Loading and validation live in [`lib/courses/course_repository.dart`](../lib/courses/course_repository.dart)
and [`tool/validate_courses.rb`](../tool/validate_courses.rb).

## manifest.json

```jsonc
{
  "language": "tamil",
  "nativeName": "தமிழ்",
  "romanization": "Tanglish",
  // Rows of the course map. A row of one draws a single node, two draw side by
  // side, three draw as a row — that alternation is what makes the path wind.
  "tree": [["basics"], ["greetings"], ["introductions", "family"]],
  "courses": [
    { "id": "basics", "title": "Basics", "icon": "egg", "color": "0xff1D998D" }
  ]
}
```

`icon` names a file in `assets/images/<icon>.png`. Every id in `tree` must have a
matching entry in `courses`, and vice versa.

Colours are **computed**, not chosen — `tool/generate_manifests.rb` solves each
course's lightness so all sixteen sit at the same relative luminance. Regenerate
rather than hand-editing them, or one node will start shouting over the others.

## Two course schemas

There are sixteen courses. The first, `words`, is a **word course**
(`"schema": 2`); the other fifteen are sentence courses and carry no `schema`
field. They are authored differently and are read by different code
(`VocabularyExerciseFactory` and `CourseExerciseFactory` respectively).

| | `words.json` | the other fifteen |
|---|---|---|
| shape | 8 levels, 85 `words` | 5-6 levels x 8-10 `questions` |
| teaches | one word against a picture | sentences |
| learner does | picks a word or a picture, or types the word | picks, orders, builds, types |

`words` is unlocked alongside `basics` from the first launch — see
`kFreeCourseCount` in `lib/views/courses/course_tree.dart`.

## notes.json

Optional. Each entry pins a short fact about the language beside one course on
the map, shown when the learner taps Mala:

```json
{
  "notes": [
    { "after": "family", "mood": "cute",
      "text": "Tamil ranks siblings before it names them: anna is older brother, thambi younger." }
  ]
}
```

`mood` picks the mascot pose (`cute`, `excited`, `wave`, `asking`). Keep notes
under 24 words and make them *teach* — generic encouragement is worse than an
empty space.

## `words.json` — the First words course

First words teaches 85 everyday words through pictures. It exists
because learners were being asked to assemble sentences out of vocabulary
nobody had taught them.

```jsonc
{
  "course": "words",
  "title": "First words",
  "description": "Everyday words in pictures, from family and food to the world outside.",
  "schema": 2,
  "levels": [
    {
      "level": 1,
      "title": "At the table",
      "words": [
        { "concept": "water", "word": "neeru" },
        { "concept": "bread", "word": "rotti", "gloss": "flatbread" }
      ]
    }
  ]
}
```

- **`concept`** names an entry in `assets/courses/concepts.json` — a shared,
  language-independent idea carrying the English label and the picture. An
  apple is an apple in every language, so those are authored once.
- **`word`** uses the course spelling. Use one word, except for Navajo
  compounds that require spaces, such as `béésh bee haneʼé`.
- **`gloss`** is optional, and narrows the concept's English label where the
  language demands it (`brother` → `elder brother`, `bread` → `flatbread`).

The first five levels still have 12 words each. My body adds 10, In the
kitchen adds 8 and Daily life adds 7. The validator checks that every
concept occurs once and has a bundled SVG. Append levels to preserve
existing progress. Languages with active Firestore releases pick up changes
to First words when the course release is published.

### Pictures

Run `ruby tool/fetch_vocab_art.rb` to fetch missing pictures from the pinned
Twemoji release (CC BY 4.0). The tool lists original SVGs in `DRAWN` and
preserves them even when refreshing the downloaded images.

### Optional picture practice

The Learn tab also offers Colours and Numbers from the first visit. Their
course IDs are `picture_colours` and `picture_numbers`. Keep both out of the
path manifest. The sentence courses still use `colours` and `numbers`.

In `assets/courses/pictures.yaml`, align each language row with the group's
keys. Quote values like 'null' that YAML would otherwise interpret as data
types. Numbers covers counting, teens, tens, shopping and quantities.
Prices intentionally revisit 50 and 100. Use `ruby tool/picture_practice_art.rb`
to regenerate the diagrams. Keep native spellings for device speech in
`course_audio/<language>/pictures.yaml` and run `ruby tool/word_scripts.rb`
to build the script hints alongside First words.

### Choosing the words

- Pick the word a person would actually say, not the most formal one.
- Avoid English loanwords. If the everyday word for *bread* is "bread", pick
  the nearest real word (`rotti`) and gloss it, or the exercise tests nothing.
- Use distinct answers within a level. If two words share a romanization key,
  the typing exercise checks their spelling to distinguish them.
- Every word should reappear later in a sentence course. This is the
  foundation, not a separate vocabulary list.

## `<course>.json`

```jsonc
{
  "course": "basics",
  "title": "Basics",
  "description": "Say who you are and ask someone the same.",
  "levels": [
    {
      "level": 1,
      "title": "Naming things",
      "questions": [ /* 8-10 questions */ ]
    }
  ]
}
```

Each course has **5-6 levels**; each level has **8-10 questions**.

## Question types

**`multiple_choice`** — the learner reads a target-language prompt and picks the
target-language reply that fits.

```json
{
  "type": "multiple_choice",
  "prompt": "Choose an appropriate response",
  "sentence": "Un peyar enna?",
  "sentenceIsTargetLanguage": true,
  "options": ["En peyar {name}.", "Enakku pasikkirathu.", "Naan veettil irukkiren."],
  "correctAnswer": "En peyar {name}.",
  "translatedSentence": "My name is {name}."
}
```

**`translate`** — the learner reads a target-language sentence and picks its
English meaning. No `translatedSentence` (the answer *is* the translation).

```json
{
  "type": "translate",
  "prompt": "Translate the sentence",
  "sentence": "Naan naalai varuven.",
  "sentenceIsTargetLanguage": true,
  "options": ["I will come tomorrow.", "I came yesterday.", "I am not coming."],
  "correctAnswer": "I will come tomorrow."
}
```

## Rules

1. **Sentences, not flashcards.** Every question teaches a whole utterance a
   learner could actually say. Teach a word by using it (`"Enakku moonu kaapi
   venum."`), never by asking "choose the word for coffee".
2. **Romanized, ASCII only.** No native script, no accented characters — the
   romanization column in `manifest.json` names the convention each language
   follows (Tanglish, Manglish, Hinglish, …).
3. `correctAnswer` must be a **verbatim** copy of one of `options`. This is the
   single most common way to break a lesson.
4. **Three options**, all plausible. Distractors should be real sentences a
   learner might confuse with the answer, not nonsense.
5. `sentenceIsTargetLanguage: true` whenever `sentence` is in the target
   language — it is what turns each word into a tappable dictionary hint.
6. `{name}` is replaced with the learner's first name at load time. Use it only
   in `basics` and `introductions`, and at most a couple of times.
7. **Difficulty ramps within a course.** Level 1 is 3-5 word sentences; the last
   level uses tense, negation, and connectors in longer sentences.
8. **No repeats.** A sentence appears once per course; distractors are reused
   only when the confusion is deliberate.
9. **Level titles are sentence case** — "Asking the shopkeeper", not "Asking The
   Shopkeeper". Titles made of target-language words keep their own
   capitalisation ("Amma, appa, anna, akka").

## dictionary.json

A flat map of every romanized word that appears in a target-language `sentence`
or `options` entry, to a short English gloss:

```json
{
  "peyar": "name",
  "enna": "what",
  "varuven": "I will come"
}
```

Keys are lowercased and stripped of punctuation on load, so `"enna?"` in a
sentence finds the `"enna"` entry. Glosses should be short enough to read in a
tooltip — for an inflected form, gloss the form ("I will come"), not the root.

Run `ruby tool/validate_courses.rb` after editing anything here; it checks the
schema, the counts, answer/option agreement, ASCII-ness, and dictionary coverage.
