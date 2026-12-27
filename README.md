<h1 align="center">Varnamala</h1>
<p align="center"><strong>A little every day. A language for life.</strong></p>
<p align="center">
  <a href="https://varnamala.org/">Open the app</a> ·
  <a href="https://varnamala.org/showcase">Try a lesson without signing in</a> ·
  <a href="https://varnamala-media.pages.dev/katha-auto-kannada.mp4">Watch a Kannada scene</a> ·
  <a href="CONTRIBUTING.md">Contribute</a>
</p>

Varnamala is a free, open-source language app for English speakers. Learn the word for water, practise introducing yourself, or find out what to say when an auto driver quotes a fare of 150 rupees.

<p align="center">
  <img width="31%" src="screenshots/readme/welcome.png" alt="Maya welcomes learners on a beach with a Try a lesson button">
  <img width="31%" src="screenshots/readme/path.png" alt="Kannada course islands with First Words, Basics and optional Colours and Numbers">
  <img width="31%" src="screenshots/readme/dev.png" alt="Dev asks Raju for a ride to Gandhi Nagar in Kannada">
</p>

## Why we build it

A person moving to Bengaluru might need to ask for a ride on their first morning. They might also want to read the destination on a bus a few weeks later. Both are good reasons to learn Kannada. You can start with the conversation and learn the script at your own pace.

We started with languages spoken across South Asia. We want the people who use a language every day to have a say in how it's taught. You can inspect a translation, suggest a more natural reply, or correct the way a letter is drawn. The [lessons](assets/courses), [handwriting paths](assets/alphabets/strokes) and [story scripts](stories) are all in this repository.

**No ads, no paid lessons, no running out of hearts.** A mistake gives you another chance to practise. When a course uses Latin letters to represent speech, the [answer checker](lib/core/answer_similarity.dart) accepts common spelling variations. For example, you can write *dhanyavaad* or *dhanyavad*.

## From a picture to a conversation

<p align="center">
  <img width="31%" src="screenshots/readme/word.png" alt="A glass of water and four Hindi words to choose from">
  <img width="31%" src="screenshots/readme/sentence.png" alt="A Tamil conversation exercise asks how to answer Unga peru enna?">
  <img width="31%" src="screenshots/readme/match.png" alt="Match Madness offers a 60-second word or letter matching game">
</p>

- **First Words** introduces 85 everyday words in pictures. Start with food and family, then learn words for body parts, kitchen ingredients and things around you.
- **Discover, Build and Recall** take a question through different kinds of practice. Pick a reply, put words in order, then type a missing word from memory.
- **Colours and Numbers** have their own progress. Practise 11 colours, count, work with prices or try fractions whenever you like. You can skip these lessons and keep moving along the main path.
- **Flashcards** bring words back when they're due for review. **Match Madness** gives you a minute to pair words with meanings or letters with sounds. Each language has its own league.

### Languages

Choose a region in the language picker. Each of the 16 available languages has 16 bundled courses.

| Region | Languages |
| --- | --- |
| South Asia | Assamese, Bengali, Gujarati, Hindi, Kannada, Malayalam, Marathi, Nepali, Odia, Sanskrit, Tamil, Telugu, Urdu |
| Europe | German, Italian, Spanish |

**Help review a starter course.** [Navajo](docs/review/navajo.yaml), [Southern Quechua](docs/review/quechua.yaml) and [isiZulu](docs/review/zulu.yaml) each have four text-only courses in debug builds. Fluent speakers can review the vocabulary and conversations before the courses open to everyone.

## Stories you can follow one line at a time

Open **Stories** after choosing your language. In Bhubaneswar, Sourav is trying to find an address when he meets a street vendor. In Hyderabad, Simran is trying to convince a new acquaintance to just call her Simran.

<p align="center">
  <img width="39%" src="screenshots/readme/sourav.png" alt="Hari calls out to customers at his dahibara cart in an Odia episode">
  <img width="39%" src="screenshots/readme/simran.png" alt="Simran introduces herself at the station in the Telugu episode Irani Chai">
</p>

Follow the highlighted words as the characters speak. Slow down a line, replay it or tap a word for its meaning. Resume the scene when you're ready. The shelf remembers where you left off.

| Series | Listen in | Episodes on the shelf |
| --- | --- | ---: |
| [Dev in the City](stories/dev-in-the-city) | Kannada or Hindi | 20 |
| [Riya in Chennai](stories/riya-in-chennai) | Tamil | 20 |
| [Meera in Kochi](stories/meera-in-kochi) | Malayalam | 20 |
| [Sourav in Bhubaneswar](stories/sourav-in-bhubaneswar) | Odia | 10 |
| [Simran in Hyderabad](stories/simran-in-hyderabad) | Telugu | 6 |

**How the characters move.** [Maya](lib/views/widgets/maya.dart), the peacock you meet on the welcome screen, and [Dev's cast](lib/views/story/scene/rive/story_rive_cast.dart) use Rive. Other series use characters and sets drawn in [Flutter and Flame](lib/views/story/scene). The reader follows the recording's playback position to keep speech, expressions and word highlights together when you pause or change speed.

## Learn where the pen goes next

<p align="center">
  <img width="36%" src="screenshots/readme/letters.png" alt="Kannada vowel and consonant tiles with pronunciation buttons">
  <img width="36%" src="screenshots/readme/letter.png" alt="The Kannada vowel ಆ with its aa reading and Hear it and Write it buttons">
</p>

Pick a letter, tap **Hear it**, then **Write it**. A moving guide shows where to start and which way to draw. Lift your finger to advance to the next stroke, or clear the pad and try again. Letters without a path have a faint outline to trace.

The sheets below come straight from the app's handwriting data. Each dot shows where to put the pen down. The colours show stroke order. Select a sheet to see it at full size.

| Kannada · 49 letters | Tamil · 35 letters | Malayalam · 49 letters |
| :---: | :---: | :---: |
| [![Kannada stroke order](screenshots/readme/strokes/kannada.png)](screenshots/readme/strokes/kannada.png) | [![Tamil stroke order](screenshots/readme/strokes/tamil.png)](screenshots/readme/strokes/tamil.png) | [![Malayalam stroke order](screenshots/readme/strokes/malayalam.png)](screenshots/readme/strokes/malayalam.png) |

The [Kannada paths](assets/alphabets/strokes/kannada.yaml) were drawn by hand. The [Tamil](assets/alphabets/strokes/tamil.yaml) and [Malayalam](assets/alphabets/strokes/malayalam.yaml) paths started as drafts from typefaces. Teachers can help check the starting points, direction and order against everyday handwriting.

## Contribute

A useful first contribution can be as small as a single word. [Open an issue](https://github.com/rshrc/Varnamala/issues) with the language, the lesson or episode, what you saw, and what you would say instead. Mention the region or dialect if it matters.

| To work on | Start here |
| --- | --- |
| A lesson, picture label or dictionary hint | [Course authoring guide](docs/course-authoring.md) and [picture practice data](assets/courses/pictures.yaml) |
| A letter or stroke | [Stroke files](assets/alphabets/strokes), [tracing pad](lib/views/characters/tracing_pad.dart) and [path tests](test/tracing_pad_test.dart) |
| A story, translation or scene | [Story format](stories/README.md) and [series catalogue](lib/courses/story/story_catalogue.dart) |
| App code or a bug report | [Contributing](CONTRIBUTING.md) and [development setup](DEVELOPMENT.md) |

### Run locally

Use Flutter 3.50 or newer with Dart 3.14 or newer, plus Ruby for the content tools. The Flutter app needs a development Firebase configuration, including the untracked `lib/firebase_options.dart`. Follow the [Firebase setup guide](FIREBASE_CONFIGURATION.md) before launching it.

```sh
git clone https://github.com/rshrc/Varnamala.git
cd Varnamala
git switch dev
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
ruby tool/story_build.rb
flutter run -d web-server --web-hostname localhost --web-port 7357
```

Open `http://localhost:7357/showcase` for the sample lessons or `http://localhost:7357/story?lang=or&episode=s1e01` for the first Odia episode. The story build generates local scene and dialogue files. Recorded voices stream separately.

### Check your changes

```sh
ruby tool/validate_courses.rb
ruby tool/story_build.rb --check
flutter test
```

The [screenshot tool](tool/screenshots/capture.mjs) uses Playwright and headless Chrome against a running app. Run it from another terminal. The tracing tests also render a standalone test pad, so copy only the three letter sheets into the gallery.

```sh
npm install --no-save --package-lock=false playwright
BASE=http://localhost:7357 OUT=screenshots/readme node tool/screenshots/capture.mjs readme
preview=$(mktemp -d)
STROKE_PREVIEW="$preview" flutter test test/tracing_pad_test.dart
cp "$preview/kannada.png" "$preview/malayalam.png" "$preview/tamil.png" screenshots/readme/strokes/
```

## Community and licence

[Join the discussion on Discord](https://discord.gg/eVpmZp4Ktt) or [support development on Patreon](https://www.patreon.com/16665184/join). Contributions help cover hosting and recorded voices.

Varnamala is distributed under the [GNU GPL v3](LICENSE). See the separate credits for [vocabulary illustrations](assets/images/vocab/LICENSE) and [story assets and voices](assets/stories/ASSETS_LICENSES.md).
