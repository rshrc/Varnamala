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
  <img width="31%" src="screenshots/readme/flashcards.png" alt="Malayalam flashcards ready for review">
</p>

- **First Words** introduces 85 everyday words in pictures. Start with food and family, then learn words for body parts, kitchen ingredients and things around you.
- **Discover, Build and Recall** take a question through different kinds of practice. Pick a reply, put words in order, then type a missing word from memory.
- **Colours and Numbers** have their own progress. Practise 11 colours, count, work with prices or try fractions whenever you like. You can skip these lessons and keep moving along the main path.
- **Flashcards** adapt to what you remember. Rate a new card **Again** to see it in ten minutes or **Easy** to see it in four days. Your review schedule stays on your device.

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

<p align="center">
  <img width="31%" src="screenshots/readme/writing-kannada.png" alt="Writing the Kannada vowel ಆ with the in-app stroke guide">
  <img width="31%" src="screenshots/readme/writing-tamil.png" alt="Practising the Tamil vowel அ with the in-app stroke guide">
  <img width="31%" src="screenshots/readme/writing-malayalam.png" alt="Tracing the Malayalam consonant ക in the app">
</p>

**Kannada, Tamil and Malayalam** have guided strokes. The dot marks where your pen starts. Follow the arrow or tap the stroke number to watch the movement again. The Kannada paths were drawn by hand. Tamil and Malayalam started from typefaces, and teachers can help refine the stroke order.

## Match Madness and leagues

<p align="center">
  <img width="31%" src="screenshots/readme/round.png" alt="Round one of Telugu Word Match with six pairs and a countdown">
  <img width="31%" src="screenshots/readme/letter-match.png" alt="A Telugu Letter Match round pairs each letter with its sound">
  <img width="31%" src="screenshots/readme/league.png" alt="Example Kannada Bronze league showing a learner in second place">
</p>

In [**Match Madness**](screenshots/readme/match.png), you start with 60 seconds. In Word Match, pair a word with its meaning. In Letter Match, pair a letter with its sound. Eight correct pairs clear a round and earn extra time. A miss costs three seconds. A run of correct answers builds a multiplier up to 5×.

**Leagues** track XP separately for each language. If you play in Telugu, your points count towards your Telugu ranking. There are eight tiers from Bronze to Diamond. The Kannada board above uses fictional learners from the [league demo](lib/views/debug/league_demo_page.dart).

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

<details>
<summary>Capture the README screenshots</summary>

Keep the app running on port 7357. In a second terminal, start the [writing screen preview](tool/screenshots/tracing.dart). It opens the app's tracing page with local preferences and a chosen letter.

```sh
flutter run -d web-server --web-hostname localhost --web-port 7358 -t tool/screenshots/tracing.dart
```

With Chrome installed, run the [capture tool](tool/screenshots/capture.mjs) in a third terminal. The browser runs headlessly with sound muted.

```sh
npm install --no-save --package-lock=false playwright
BASE=http://localhost:7357 OUT=screenshots/readme node tool/screenshots/capture.mjs readme
```

</details>

## Community and licence

[Join the discussion on Discord](https://discord.gg/eVpmZp4Ktt) or [support development on Patreon](https://www.patreon.com/16665184/join). Contributions help cover hosting and recorded voices.

Varnamala is distributed under the [GNU GPL v3](LICENSE). See the separate credits for [vocabulary illustrations](assets/images/vocab/LICENSE) and [story assets and voices](assets/stories/ASSETS_LICENSES.md).
