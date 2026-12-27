<h1 align="center">Varnamala</h1>
<p align="center"><strong>A little every day. A language for life.</strong></p>
<p align="center">Free, open-source language learning for English speakers</p>
<p align="center">
  <a href="https://varnamala.org/"><strong>Start learning</strong></a> ·
  <a href="https://varnamala.org/showcase">Try a lesson without signing in</a> ·
  <a href="https://varnamala-media.pages.dev/katha-auto-kannada.mp4">Watch a scene with sound</a>
</p>

## Why we built Varnamala

**A language can have millions of speakers and still be missing from your favourite language app.**

When we wanted to learn Spanish, French or English, we had plenty of choices. When we looked for Kannada, Malayalam, Assamese and Odia on Duolingo, we came up empty. We built Varnamala for the languages we kept looking for.

And then there were the [hearts](https://blog.duolingo.com/duolingo-energy/). Get enough answers wrong and your practice session could end just when you needed it most.

> **If you get a sentence wrong five times, you should get a sixth try. Immediately.**

That’s how Varnamala works. No hearts to lose. No energy to refill. No ads or paid lessons. Take as many attempts as you need.

<p align="center">
  <img width="31%" src="screenshots/readme/welcome.png" alt="Maya welcomes learners on a beach with a Try a lesson button">
  <img width="31%" src="screenshots/readme/path.png" alt="Kannada course islands with First Words, Basics and optional Colours and Numbers">
  <img width="31%" src="screenshots/readme/letters.png" alt="Kannada vowels and consonants with pronunciation buttons">
</p>

## Which language do you wish you could learn?

We started in South Asia. We also want to make room for languages with smaller communities, especially those that families are working to pass on to the next generation. Speakers should get to decide how their language is taught, which varieties to include and what to share.

Today you can choose from **16 languages**, each with 16 courses.

| Region | Available now |
| --- | --- |
| South Asia | Assamese, Bengali, Gujarati, Hindi, Kannada, Malayalam, Marathi, Nepali, Odia, Sanskrit, Tamil, Telugu, Urdu |
| Europe | German, Italian, Spanish |

**Help review three new languages.** [Navajo](docs/review/navajo.yaml), [Southern Quechua](docs/review/quechua.yaml) and [isiZulu](docs/review/zulu.yaml) each have four text-only starter courses available in debug builds. We’re looking for people who can tell us when a sentence sounds odd, which variety they speak and how they’d say it at home.

Missing your language? [Tell us about it](https://github.com/rshrc/Varnamala/issues). If you’d like to help build a course, tell us what a newcomer should be able to say by the end of their first week.

## The first time nobody has to translate the joke

Simran has barely stepped off the train in Hyderabad when someone calls her *Simran garu*.

> **Simran**　“Garu? I’m only twenty-five! Just Simran is fine.”<br>
> **Chaitu**　“Everyone’s garu here, madam. Even the auto driver!”

A dictionary can tell you that *garu* is a term of respect. In [Simran’s first episode](stories/simran-in-hyderabad/s1e01/te.yaml), you hear how two strangers use it to tease each other.

<p align="center">
  <img width="31%" src="screenshots/readme/dev.png" alt="Dev asks Raju for a ride to Gandhi Nagar in Kannada">
  <img width="31%" src="screenshots/readme/simran.png" alt="Simran introduces herself at the station in the Telugu episode Irani Chai">
  <img width="31%" src="screenshots/readme/sourav.png" alt="Hari calls out to customers at his dahibara cart in an Odia episode">
</p>

**Stories** brings you 76 animated episodes across five original series. Words light up as the characters speak. Tap one to pause and see its meaning. Slow the conversation down, replay a line or pick up tomorrow where you left off.

| Series | Language | The opening scene | Episodes |
| --- | --- | --- | ---: |
| [Dev in the City](stories/dev-in-the-city) | Kannada, Hindi | Dev wants the meter on. Raju says it’s broken. | 20 |
| [Riya in Chennai](stories/riya-in-chennai) | Tamil | It’s noon at Chennai Central. Riya has a destination, a budget and a very long line of autos. | 20 |
| [Meera in Kochi](stories/meera-in-kochi) | Malayalam | Meera has the wrong bag. Grandma is on the phone asking about the only copy of a family photo. | 20 |
| [Sourav in Bhubaneswar](stories/sourav-in-bhubaneswar) | Odia | Sourav brings a box of sweets from Kolkata and starts an argument about who invented rasagola. | 10 |
| [Simran in Hyderabad](stories/simran-in-hyderabad) | Telugu | Simran arrives from Ludhiana with a tin of homemade pinni for a woman famous for her own sweets. | 6 |

### The full Rive port is in progress

[Maya](lib/views/widgets/maya.dart), the peacock who greets you, and the [cast of Dev in the City](lib/views/story/scene/rive/story_rive_cast.dart) already use Rive. We’re working towards moving every series to Rive. Riya, Meera, Sourav and Simran currently use the [Flutter and Flame scene engine](lib/views/story/scene/story_panel_game.dart). We haven’t set a completion date for the full port.

Both systems follow the recording’s playback position. Pause mid-sentence to look up a word and the characters pause with you. When you resume, their gestures, lip movements and the highlighted words stay together.

## From recognising a word to saying it yourself

<p align="center">
  <img width="31%" src="screenshots/readme/word.png" alt="A glass of water and four Hindi words to choose from">
  <img width="31%" src="screenshots/readme/sentence.png" alt="A Tamil conversation exercise asks how to answer Unga peru enna?">
  <img width="31%" src="screenshots/readme/flashcards.png" alt="Malayalam flashcards ready for review">
</p>

Each course path opens with **85 illustrated words**. In the conversation lessons, you practise a question in different ways. Take the Tamil question *Unga peru enna?* (“What’s your name?”).

| Stage | What you do |
| --- | --- |
| Discover | Listen to the question and recognise a reply that makes sense. |
| Build | Arrange the words of a reply in the right order. |
| Recall | Supply a missing word from memory. |

People spell South Asian languages in Latin letters in different ways. If you type *dhanyavaad* and the lesson uses *dhanyavad*, the [answer checker](lib/core/answer_similarity.dart) understands both. When you do get an answer wrong, you can try it again in a different exercise.

**Colours and Numbers** are optional. Practise 11 colours, count, work with prices or try fractions without interrupting your main course. **Flashcards** keep a separate review schedule on your device. Mark a new card **Again** to see it in ten minutes or **Easy** to see it in four days.

## Follow the pen

<p align="center">
  <img width="31%" src="screenshots/readme/writing-kannada.png" alt="Writing the Kannada vowel ಆ with the in-app stroke guide">
  <img width="31%" src="screenshots/readme/writing-tamil.png" alt="Practising the Tamil vowel அ with the in-app stroke guide">
  <img width="31%" src="screenshots/readme/writing-malayalam.png" alt="Tracing the Malayalam consonant ക in the app">
</p>

Pick a letter and tap [**Write it**](screenshots/readme/letter.png). The dot shows where to start. Follow the arrow, lift your finger and watch the next stroke play. Tap the stroke number to replay it, or the speaker to hear the letter.

The three screens show **Kannada ಆ**, **Tamil அ** and **Malayalam ക**. The Kannada paths were drawn by hand. Tamil and Malayalam began as drafts from typefaces, and teachers can help refine the stroke order. Other letters have a faint outline to trace.

## Match Madness and leagues

<p align="center">
  <img width="31%" src="screenshots/readme/round.png" alt="Round one of Telugu Word Match with six pairs and a countdown">
  <img width="31%" src="screenshots/readme/letter-match.png" alt="A Telugu Letter Match round pairs each letter with its sound">
  <img width="31%" src="screenshots/readme/league.png" alt="Example Kannada Bronze league showing a learner in second place">
</p>

[**Match Madness**](screenshots/readme/match.png) gives you 60 seconds. Match words to meanings or letters to sounds. Eight pairs earn extra time. A miss costs three seconds. Keep a streak going and the multiplier climbs to 5×. When the clock hits zero, you can play again straight away.

**Leagues** run separately in each language, from Bronze to Diamond. Play in Telugu and the XP goes towards your Telugu ranking. The example above shows a Kannada league with fictional learners from the [demo](lib/views/debug/league_demo_page.dart).

## Help shape a language course

A good first contribution might be a single line of dialogue. If nobody in your town would say it that way, [open an issue](https://github.com/rshrc/Varnamala/issues) with the lesson or episode, the line you saw, and what you’d say instead. Include the region or dialect if it matters.

You can edit the words, stories and pen strokes without writing Dart.

| What you want to change | Where to start |
| --- | --- |
| A translation, picture label or word hint | [Course authoring guide](docs/course-authoring.md) · [Course files](assets/courses) · [Picture lessons](assets/courses/pictures.yaml) |
| How a letter is written | [Ordered SVG paths in YAML](assets/alphabets/strokes) · [Tracing pad](lib/views/characters/tracing_pad.dart) · [Stroke tests](test/tracing_pad_test.dart) |
| A scene or conversation | [Story authoring guide](stories/README.md) · [Series catalogue](lib/courses/story/story_catalogue.dart) |
| How questions turn into exercises | [Exercise generator](lib/application/lesson/course_exercise_factory.dart) · [Contributing guide](CONTRIBUTING.md) |

## Run Varnamala locally

The app uses Flutter and Firebase. Courses ship with the app, and Firestore can supply newer versions. Ruby compiles the story scripts into scenes and dialogue. The recorded voices stream separately.

You’ll need Flutter 3.50 or later, Dart 3.14 or later and Ruby. Follow the [development guide](DEVELOPMENT.md) and [Firebase setup](FIREBASE_CONFIGURATION.md) to obtain the development configuration, including the untracked `lib/firebase_options.dart`.

```sh
git clone https://github.com/rshrc/Varnamala.git
cd Varnamala
git switch dev
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
ruby tool/story_build.rb
flutter run -d web-server --web-hostname localhost --web-port 7357
```

Open `http://localhost:7357/showcase` for the sample lessons or `http://localhost:7357/story?lang=or&episode=s1e01` for the first Odia episode.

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

## Keep it free

[Join us on Discord](https://discord.gg/eVpmZp4Ktt) to talk about a language or meet other contributors. If you’d like to help cover the cost of hosting and recording voices, [support Varnamala on Patreon](https://www.patreon.com/16665184/join).

The code is available under the [GNU GPL v3](LICENSE). The [vocabulary illustrations](assets/images/vocab/LICENSE) and [story assets and voices](assets/stories/ASSETS_LICENSES.md) have their own credits and licensing terms.
