# Varnamala - Duolingo-Style Language Learning App

## Project Overview

**Varnamala** is a Flutter-based language learning app inspired by Duolingo. It teaches thirteen South Asian languages (Assamese, Bengali, Gujarati, Hindi, Kannada, Malayalam, Marathi, Nepali, Odia, Sanskrit, Tamil, Telugu, Urdu) and three European ones (Spanish, Italian, German). French, Navajo, Quechua and Zulu have all sixteen courses and Cherokee four; all five are open, the last four as text-only previews awaiting a native speaker's review, and French is recorded only for its first four courses. The app uses Firebase for backend services and follows a clean architecture pattern.

---

## Architecture

### Layer Structure
```
lib/
├── application/       # State management (Providers)
├── core/              # Enums, extensions, utilities
├── courses/           # Loading + lookup for course content (the content
│   └── alphabets/     #   itself lives in assets/courses/, not in Dart)
├── di/                # Dependency injection (GetIt + Injectable)
├── domain/            # Domain models (Course, User, etc.)
├── routing/           # Auto Route configuration
├── service/           # App services (Preferences, locator)
└── views/             # UI layer organized by feature
```

### Key Patterns
- **State Management**: Provider + ChangeNotifier
- **Dependency Injection**: GetIt with Injectable annotations
- **Routing**: Auto Route with code generation
  Never use `Navigator.of` or material push routes. The home tabs are child
  routes of `/home`, listed in `HomeDestination` and `routing.dart`. A page that
  opens over them uses `AppBackButton`, or `context.router.leave()` on its own
  close button, so it still has a way out after a refresh or from a shared link.
  Every route names its `path:` (`/choose-language`, `/sign-in`, `/match`): one
  without gets an address from its class name, like `/lang-choice-route`.
  Old addresses stay as `RedirectRoute`s; `test/home_routes_test.dart` fails
  on any path containing "route".
- **Models**: Freezed for immutable data classes with JSON serialization
- **Live data**: never build a stream inside `build`. A new stream object
  per rebuild makes `StreamBuilder` cancel, resubscribe and draw a spinner (or
  count up from zero) on every tab switch. The learner's own document is
  watched once, by `UserDocument` (`lib/service/user_document.dart`); read a
  field with `getIt<UserDocument>().select('name', read)`, and anything else
  live through a kept `SharedLatest` (`lib/core/shared_latest.dart`), passing
  its `latest` as `initialData`. Never stream a whole collection.
- **Scrolling**: anything that grows with data is a lazy sliver
  (`SliverList.builder`), not a `Column` in a scroll view. A value that changes
  many times a second gets its own `ValueNotifier`, listened to by the one
  widget that draws it, never `notifyListeners()` on a page's controller.

---

## Firebase Services

| Service | Purpose | Status |
|---------|---------|--------|
| **Authentication** | Google Sign-In, user management | ✅ Implemented |
| **Firestore** | User data, scores, leaderboards | ✅ Implemented |
| **Analytics** | User behavior tracking | ✅ Implemented |
| **Crashlytics** | Error reporting | ✅ Implemented |
| **Messaging** | Push notifications | 🔧 Setup Done |
| **Storage** | Asset storage | 🔧 Setup Done |

### Firestore Collections
```
users/
├── {userId}/
│   ├── name: string
│   ├── email: string
│   ├── profileImage: string
│   ├── score: number (XP)
│   ├── streak: number
│   ├── lastStreakDate: timestamp
│   └── languages: array<string>
```

---

## Duolingo Features - Implementation Status

### ✅ Currently Implemented
- [x] Google Authentication
- [x] Course tree with progressive levels
- [x] Multiple choice questions
- [x] Translation exercises  
- [x] XP scoring system
- [x] Basic streak tracking
- [x] Leaderboard (top 30, per language)
- [x] Character/alphabet practice
- [x] Practice tab (flashcards, Match Madness, streak repair, outfits)
- [x] Multi-language support (16 languages x 16 courses; French, Navajo, Quechua and Zulu also 16 courses each as drafts, Cherokee 4)
- [x] Tap-a-word dictionary hints inside lesson sentences
- [x] First words: 85 illustrated words, plus optional Colours and Numbers practice
- [x] Typed answers judged on the word, not its spelling

### 🔴 Features Needed (Firebase-Based)

#### Gamification System
- [ ] **Leagues/Tiers** - Amethyst, Pearl, Ruby, Emerald, Diamond, etc.
  - Weekly league progression
  - Top 10 promotion, bottom 5 demotion
  - League-specific leaderboards
  
- [ ] **XP System Enhancement**
  - XP boost multipliers
  - Daily XP goals
  - XP for completing lessons, streaks, challenges

- [ ] **Streak System**
  - Streak freeze purchase/activation
  - Weekend amulet
  - Streak repair with gems
  - Streak milestone rewards (7, 30, 100, 365 days)

- [ ] **Hearts/Lives System**
  - Limited hearts for mistakes
  - Heart refill timers
  - Unlimited hearts (premium)

- [ ] **Gems/Lingots Currency**
  - Earn from achievements
  - Purchase power-ups
  - Streak freezes

#### Notifications & Reminders
- [ ] **Daily Practice Reminders**
  - Customizable reminder times
  - Smart notifications based on user patterns
  - Streak-at-risk warnings

- [ ] **Push Notification Types**
  - Lesson reminders
  - Streak maintenance
  - Friend activity
  - Achievement unlocks
  - League updates

#### Social Features
- [ ] **Friends System**
  - Add friends by username/email
  - Friend activity feed
  - Challenge friends

- [ ] **Achievements/Badges**
  - Lesson milestones
  - Streak achievements
  - Social achievements
  - Language-specific badges

#### Course Features
- [ ] **Skill Levels**
  - Crown levels (0-5 per skill)
  - Legendary skill unlock
  - Skill degradation over time

- [ ] **Learning Modes**
  - Stories mode
  - Speaking exercises (using flutter_tts)
  - Listening exercises
  - Fill-in-the-blank
  - Word matching (partially done)

---

## UI Theming Guidelines

### Color Palette (Differentiate from Duolingo)
```dart
// Primary: Teal/Cyan instead of Duolingo's green
const primaryColor = Color(0xff25D5C8);     // Current - Keep this
const primaryDark = Color(0xff1AB3A8);
const primaryLight = Color(0xff5DE8DC);

// Accent: Coral/Salmon for actions
const accentColor = Color(0xffFF6B6B);

// Success: Gold/Amber instead of green checkmarks
const successColor = Color(0xffFFD93D);

// League Colors - Use jewel tones
const amethystLeague = Color(0xff9B59B6);
const pearlLeague = Color(0xffF5F5F5);
const rubyLeague = Color(0xffE74C3C);
const emeraldLeague = Color(0xff27AE60);
const diamondLeague = Color(0xff3498DB);
```

### Colour Themes

Six themes, each shipping a light and a dark build. Palette and light/dark are
**independent** axes: picking "Marigold" does not also decide day or night.
Five are taste (Peacock, Marigold, Emerald, Amethyst, Crimson); "High contrast"
is a functional option for low vision, glare and cheap screens.

`lib/views/theme_palette.dart` holds the whole system:

- `AppPalette` describes a theme as **hue relationships** (primary, secondary,
  neutral, plus semantic hues) rather than a list of hex codes. Adding a palette
  is a handful of numbers appended to `appPalettes`.
- `buildAppTheme(palette, brightness)` derives every colour at fixed lightness
  targets and returns the `ThemeData`.
- `VarnamalaColors` is a `ThemeExtension` carrying the roles Material has no
  slot for (`info`, `success`, `warning`, `danger`, `violet`, `shadowTint`,
  `pathGradient`). `context.appSuccess` and friends read from it, so widgets
  never name a palette.

Rules when touching colour:

- **Never** hardcode a colour in a widget. Use `context.app*` or
  `Theme.of(context).colorScheme`. A `CustomPainter` has no context, so pass
  colours into its constructor (see `SplashBackgroundPainter`).
- `success` stays green and `danger` stays red in every palette, and the two are
  kept apart in *lightness* as well as hue, so "right" and "wrong" survive both
  a theme change and colour blindness.
- Warm hues (roughly 25-100 degrees) stay bright and take dark text; dragged
  dark enough for white text they just turn brown. `_isLuminousHue` handles it.
- **Course node colours come from the theme, not the course JSON.** The
  `"color"` field in each manifest is legacy and no longer drawn: nodes take
  their colour from `VarnamalaColors.courseColor(pathIndex)`, which fans hues
  around the palette's own hue. Anything that colours the course path must go
  through the palette, or changing theme leaves the main screen unchanged.
- Light-mode accents sit darker than the palette's headline colours: they are
  small marks on a near-white card, and amber and green have to come a long way
  down to clear 3:1 there. The large surfaces carry the brightness instead.
- `test/theme_contrast_test.dart` checks **every palette in both modes** for
  WCAG contrast. A new palette that fails it does not ship.

### Responsive Layout

The app is drawn as a phone-width column; wider windows get *space around* that
column, never a stretched version of it. `lib/core/responsive.dart` owns the
breakpoints (`Breakpoint.compact/medium/expanded/large`), the content-width caps
(`ContentWidth.column/path/feed/grid`), and `ContentBounds`, which centres a
screen's content and is a no-op on a phone.

- Wrap any new full-screen content in `ContentBounds` rather than letting it
  fill the window.
- Navigation is a bottom bar up to `medium` and a `NavigationRail` from
  `expanded` up; both read the same `homeDestinations` list.
- Prefer `SliverGridDelegateWithMaxCrossAxisExtent` over a fixed
  `crossAxisCount`, so grids gain columns instead of inflating tiles.
- Snackbars are floating, and `SnackBarWidthCap` (wired in under
  `MaterialApp.builder`) caps them at the reading column on anything wider than
  a phone — otherwise four words stretch across a desktop. Don't set `width` or
  `behavior` at a call site; the cap is global so new call sites inherit it.

### Leagues are per language

A league is a board of people learning **the same language**. Before that, one
global board ranked everybody on XP earned in any language, so a Hindi learner's
grind outranked the people actually learning Tamil.

- `users/{uid}` carries `leagueByLanguage` and `leagueXpByLanguage` maps
  alongside the original account-wide `league` and `leagueXp`, which stay as the
  fallback and the migration source.
- `LeaderboardEntry.leagueFor` / `.leagueXpFor` read the map and fall back to
  the account-wide values, so an account that has not opened the app since the
  split still shows its real tier rather than looking demoted to Bronze.
- The board query filters `where('languages', arrayContains: language)`
  **server-side**. Filtering a global top-300 slice afterwards would leave a
  small language's board nearly empty while excluding its active learners.
  That needs the composite index in `firestore.indexes.json` - deploy it with
  `firebase deploy --only firestore:indexes` or the leaderboard throws.
- `GameProvider.languageLeagueMigration` runs once per account on launch. It
  carries the **tier to every language** the learner already has, and the
  **XP to exactly one** - the language they were studying. Crediting XP
  everywhere would put a Hindi learner's total on the Tamil board. It also
  backfills `languages` from `preferredLanguage`, because an account with an
  empty array would vanish from every board.
- **Maintainers are kept off the boards.** `excludedFromLeagues` on the user
  document, set with `bun run admin/scripts/exclude-from-leagues.ts <email>`
  (`--list` to see who, `--include` to undo). A flag rather than a list of
  addresses in the app, because the web bundle is public and hardcoding staff
  emails there would publish them.
- XP writes carry their language: `awardXP(..., language: course.language)`.
  Anything new that awards XP must pass one, or it falls back to the learner's
  stored `preferredLanguage`.

### Speech: why the accent is wrong, and what fixes it

`SpeechService` picks a voice **per language, per utterance**, and every
`SpeakButton` offers normal and slow playback. It used to pick one Indian
English voice once for the whole app, so Kannada, Tamil and Hindi were read by
the same English reader.

That is only half the problem, and the remaining half is content, not code:

**Lesson text is romanized.** `akki`, `neeru`, `vanakkam` are Latin letters. An
English voice applies English vowels to them, which is the accent you hear. A
native voice does not automatically fix it - a `kn-IN` engine handed Latin text
will usually read it as English too, or refuse.

Genuinely fixing pronunciation needs the **native script** to reach the engine.
Three ways, in increasing order of cost:

1. **Author it.** The script hints for First words and picture practice come
   from `course_audio/<language>/words.yaml` and `pictures.yaml`. Rebuild the
   bundled hints with `ruby tool/word_scripts.rb`. See `lib/service/word_scripts.dart`
   for the languages that support these hints.
2. **Transliterate at runtime.** Brahmic scripts are code-point aligned
   (Devanagari U+0900, Bengali U+0980, Kannada U+0C80 ...), so one
   romanization-to-Devanagari mapping plus an offset covers eight of the nine
   script families. Tamil has a smaller consonant inventory and Urdu is
   Perso-Arabic, so both need their own path.
3. **Bundle recordings.** Perfect, and the only option that fixes prosody, but
   it takes one recording per word before a single sentence is covered.

Whichever lands, keep the fallback: `SpeechService.hasNativeVoice` reports
whether the device can actually read the language, because Kannada and Odia
voices are common on Android and rare in desktop browsers. Native script sent
to a device with no matching voice is worse than romanization, not better.

### Lesson audio: recorded, one language at a time

Options 1 and 3 above, combined, for Kannada first: every line a lesson reads
aloud (each First words word and each question's `sentence`) is written out in
its own script and recorded with ElevenLabs. **Lines are looked up by their
romanized text**, so the app never needs the script and the course JSON is
untouched.

```
course_audio/voices.yaml             model, settings, each language's voice
course_audio/<language>/<course>.yaml   romanized line -> native script (by hand)
course_audio/<language>/recordings.yaml romanized line -> MP3 (by the recorder)
```

```bash
ruby tool/render_course_audio.rb check kannada          # every spoken line has script?
ruby tool/render_course_audio.rb kannada --dry-run      # what it would record, and the cost
ruby tool/render_course_audio.rb kannada --limit 10     # a sample to listen to first
ruby tool/course_audio_cdn.rb push kannada              # -> course-audio-kn.pages.dev
```

- `SpeechService.speak` tries `RecordedSpeech` first and falls back to the
  device voice for anything unrecorded: lines with `{name}`, a language with no
  site yet, or no network. The slow button plays the same file at 0.72x.
- The MP3s are on their own Cloudflare Pages site per language
  (`course-audio-<code>`), separate from the stories'. File names are a fingerprint
  of script + voice + settings, so they are cached for a year; only
  `index.json` is short-lived. `./deploy` pushes them alongside the stories'.
- The script is transcribed **as the course writes the line**, colloquial forms
  and all, so what is heard matches what is read. A wrong line is fixed in the
  course first, then in the script; the recorder re-records only what changed.
- Editing a course sentence orphans its recording until the script entry is
  updated and the recorder re-run: `check` lists the stale entries.
- Adding a language: a `languages:` row in `voices.yaml`, then one YAML file
  per course. `check` holds every line to the script's Unicode block.
- **Drafting script.** `ruby tool/draft_script.rb build <language>` writes the
  course YAML from a hand-written word list, `course_audio/<language>/lexicon/words.yaml`
  (romanized word or phrase -> script; longest phrase wins), and never
  overwrites a line already there. `missing` lists words with no entry, `try`
  drafts one line. It knows each language's glued endings (Nepali *ko*, *lai*;
  Assamese *tu*, *ot*) and punctuation (। and ۔). A word that means two things
  (Urdu *badal* change/cloud, Assamese *so* right) gets a phrase entry.
- **Own spelling.** Spanish, Italian, German and French carry `spelling: own`:
  each line is its own script and a letter is said by its name from the
  alphabet table, so they need no YAML. All four are recorded.
- **No neighbour's voice.** Nepali and Urdu sounded like Hindi because a device
  without their voice fell back to a Hindi reader. `speechLocaleFallbacks`
  never lists another language's locale for a recorded language.
- **Script comes before recordings.** Kannada, Tamil, Malayalam, Odia,
  Telugu, Nepali, Urdu and Assamese are scripted and recorded (the last three
  on 2027-01-01, with no speaker's review yet). Hindi is scripted only (not yet
  reviewed by a native speaker, nothing recorded). Its script already drives
  Match Madness tiles and lesson hints, and `./deploy` skips a language with
  no recordings. Add the language to `loadWordScripts` once its
  `word_scripts.json` exists.
- **Letters are lines too.** Every letter in `lib/courses/alphabets/<language>.dart`
  is a spoken line keyed by the letter itself, its script in
  `course_audio/<language>/alphabet.yaml`; Letter Match reads a tapped letter
  through `SpeechService`. A bare letter is the hardest thing to send the
  voice: Kannada's ಋ came back as two syllables (now scripted ರು, as it is
  said) and ಡ was cut off mid-vowel (now `ಡ!`). Listen to every letter.
- New recordings are trimmed of trailing silence and the end-click ElevenLabs
  sometimes leaves (`tool/lib/audio_tail.rb`).
- In a `_headers` file, a later rule for the same path **adds** to an earlier
  one: without `! Cache-Control`, `index.json` was served with both rules'
  headers and browsers kept it for a year.

### Letter tracing: stroke paths are YAML

The tracing pad's guided mode reads `assets/alphabets/strokes/<language>.yaml`:
each letter, then its strokes in writing order, one SVG path per line in a
100-unit square (`M x y v1` is a dot; a tap completes it). `LetterStrokes`
(`lib/courses/alphabets/letter_strokes.dart`) loads every file in the folder;
a letter with no entry falls back to the faint glyph.

- Kannada was drawn by hand. Tamil and Malayalam are **drafts** from
  `ruby tool/draft_strokes.rb <language> <font.ttf>` (Noto Sans Tamil and Noto
  Sans Malayalam, weight 500). It thins the rendered letter to a centre line and
  walks it, so stroke order is a guess until a teacher checks it. Fix a letter
  by hand in the YAML; re-running the tool overwrites the whole file.
- `STROKE_PREVIEW=<dir> flutter test test/tracing_pad_test.dart` draws every
  script's letters, strokes coloured in order (red, blue, green, orange...)
  with a dot where the pen goes down. The test also requires every letter the
  app teaches to have a path in the square.

### Answer feedback sounds

The strike lands instantly and the ring is gone inside half a second - a miss
in under 300ms, a hit in about 500 - against originals that ran one to three
and a half seconds and varied by seven LUFS, so a verdict was still playing
while the learner answered the next exercise.

Correct **rises and is bright** (~1400Hz), wrong **falls and is dark**
(~170Hz). The contour carries the verdict, not the timbre, so it survives a
cheap phone speaker. The miss also peaks 3dB lower: a mistake sends you back
for practice, it does not tell you off.

They are synthesised, not sampled - `ruby tool/generate_sounds.rb` (needs
ffmpeg). What keeps them from sounding like a beep is written up at the top of
that file: inharmonic partials, per-partial decay rates, a noise transient for
the mallet, and a short tail.

### Answer feedback

Checking an answer has to *land*. Three channels fire together, and all three
matter — a learner who has one of them switched off (silent phone, colour
blindness, no haptics) still gets the verdict:

- **Sound and haptics.** `lib/views/lesson/lesson_screen.dart` calls
  `AudioController` and `HapticFeedback` the moment `submit()` returns. This
  was wired only into the legacy renderer and Match Madness for a long time,
  so the lessons everyone actually plays checked answers in silence.
- **The answer itself.** Exercise views take an `ExerciseEvaluation?`
  (`lib/views/lesson/exercises/exercise_evaluation.dart`) — null while
  answering, set once checked — and paint the verdict onto the thing the
  learner touched: the chosen tile goes green or red, and on a miss the right
  answer lights up too. **Any new exercise view must accept it.** Fading the
  whole exercise out is not feedback; it reads as "disabled".
- **The band.** `InteractiveFeedbackPanel` grows in under an `AnimatedSize` so
  the footer does not jump under a thumb, carries Mala, and rotates its wording
  off a hash of the exercise id rather than a `Random`, so it does not reshuffle
  between rebuilds of the same frame.

The CHECK/CONTINUE button is a `ChicletAnimatedButton`, not a flat one. The
press is part of the feel.

### Design Principles
- Use rounded corners (16-24dp radius)
- Subtle shadows instead of heavy borders
- Gradient backgrounds for league cards
- Custom mascot "Mala" (peacock) as guide character

---

## Course Data Structure

Lesson content is **data, not code**. It lives in `assets/courses/<language>/` as
JSON — one directory per language, one file per course, plus a manifest and a
dictionary. Editing a lesson never means touching Dart.

```
assets/courses/
  concepts.json      the 85 shared word-course ideas: English label + picture
  tamil/
    manifest.json    course order, tree layout, icon + colour per course
    dictionary.json  romanized word -> English gloss (tap-a-word hints)
    notes.json       Mala's roadside asides, one per course
    words.json       "schema": 2 - 8 levels, 85 words, no sentences
    basics.json      5-6 levels, 8-10 questions each
    greetings.json
    ...              16 courses per language
```

**Two schemas.** `words.json` is the First words course: bare vocabulary
against pictures, marked `"schema": 2`. The other fifteen teach sentences and
carry no `schema` field. They are built by different factories
(`VocabularyExerciseFactory` and `CourseExerciseFactory`) and validated by
different branches of `tool/validate_courses.rb`.

**First words comes first, and is unlocked alongside Basics.** Learners were
being asked to assemble sentences out of vocabulary nobody had taught them.
`kFreeCourseCount` in `lib/views/courses/course_tree.dart` opens both from the
first launch.

**Firestore is the live source; bundled JSON is the fallback.** All 13
languages are on an active release (`courseConfig/<language>.activeReleaseId`),
so `_remoteContent` wins and **editing this repo does not reach users until the
release is republished**:

```bash
cd admin
bun run scripts/show-releases.ts                 # what every language serves
bun run scripts/publish-release.ts --dry-run     # print, write nothing
bun run scripts/publish-release.ts               # publish + activate all 13
bun run scripts/publish-release.ts tamil         # one language
```

A course in the manifest with no file yet is skipped by the publisher and
dropped by the app, which is how First words rolls out one language at a time.
Both loaders tolerate a missing course file; neither tolerates a release with
no courses at all, which falls back to bundled JSON.

**Deploying the web build.** `index.html` and `flutter_service_worker.js` are
served `no-cache` (`firebase.json`). Without that, `index.html` inherits
Firebase's default `max-age=3600` and returning browsers boot the previous app
shell for an hour after a deploy - new content against old code, which locks
courses that should be open.

**Inserting a course ahead of existing progress.** `pathUnlockedThrough` reads
the watermark off the *last completed* course, never the first unfinished one.
Reading it the other way means a new course at the head of the path re-locks
every course a learner has already finished — and because a node checks its
lock before its completion, their finished nodes stop opening at all.

**Full schema, content rules and examples: [`docs/course-authoring.md`](docs/course-authoring.md).**

Loaded by `lib/courses/course_repository.dart`, which caches per language and
splices the learner's first name into the `{name}` placeholder at read time.

### Loanwords, names, and what can become a question

Roughly 7% of every dictionary is entries that gloss to themselves — English
loanwords (`filter -> filter (coffee)`, `bus -> bus`), proper names, months and
place names. They **belong** in the dictionary, because a learner reading a
sentence still wants the tap-a-word hint.

They must never become questions. Asking a Kannada learner to type "filter", or
to match "bus" with "bus", tests nothing about Kannada. `glossTeachesNothing`
in `lib/courses/word_dictionary.dart` is the single gate for this, and the
exercise factory consults it. Anything new that generates questions from the
dictionary must consult it too.

Where a pair is shown **side by side**, `looksLikeItsGloss` is stricter: it
also catches loanwords spelled the way they are said (*paas* "pass", *saar*
"sir", *tikat* "ticket", *bill-a* "the bill", *méxico* "Mexico"). For romanized
courses (`romanized: true`) it also catches English with a case ending
(*officela*, *hotelge*, *chennaila*) and with its vowels moved (*aappil*
"apple", *disembar*). Spanish, Italian and German keep their cognates:
*familia* is Spanish. Lessons keep the plain rule, so a cognate in a sentence
can still be taught.

Run `ruby tool/find_untranslated_glosses.rb` to see the share per language.

### Match Madness: the learner's own words

Word Match used to deal random entries from the whole dictionary, so a learner
on their second lesson was asked about words three courses away, and respelled
loanwords put English in both columns. Now:

- **Words come from the path.** `LearnedWords.fromPath`
  (`lib/courses/match/learned_words.dart`) takes every level the learner has
  reached: finished courses, finished levels, and the level they are on. A new
  learner is topped up from the levels just ahead to twelve words, so the first
  board is First words with pictures. German words keep the capital they
  have mid-sentence (`LearnedWord.spelling`).
- **A word tile shows the language's own script**, romanization underneath,
  and a meaning tile shows the First words picture. Scripts come from
  `word_scripts.json`, which `ruby tool/word_scripts.rb` now also fills from
  the lesson sentence scripts, lined up word by word (`--report` lists words
  left out because their sentences disagree, like *bele* ಬೇಳೆ/ಬೆಲೆ).
- **A tapped word speaks only if it would sound right**: a recording, or its
  script and a native device voice (`SpeechService.canSay`). Latin letters
  read by an English voice is the accent problem all over again.
- **It remembers.** `MatchDeck` keeps a Leitner box per word
  (`WordMemory`, saved per language by `MatchMemory` as
  `matchMemory.v1.<language>`). A clean match moves a word up once a run; a
  miss moves both words in the wrong pair down and brings the word back three
  draws after it is matched. Box 4 is mastered. Missed and still-learning
  words come round most, and at most two new words share a board.
- **A miss teaches**: the coach says what the tapped word means until the
  next match. Five in a row puts two seconds back. Round clears and streaks
  share one allowance of `maxBonusSeconds` (60) per game, and the clock never
  stops, so every game ends within two minutes however well it is played. The results lead with the
  words to go over, then mastered / learning / new.

### Question types

Course JSON authors two, and the factories turn them into varied interactions
at load time rather than the JSON naming each one:

| type | learner sees | learner picks |
|---|---|---|
| `multiple_choice` | a target-language prompt | the target-language reply that fits |
| `translate` | a target-language sentence | its English meaning |

`CourseExerciseFactory` derives choice, word bank, sentence order, fill-blank
choice and fill-blank text from those. `VocabularyExerciseFactory` derives
picture-to-word, word-to-picture, listen-to-picture and type-the-word from
`words.json`.

**No character arranging.** Dragging graphemes into a word was generated with
exactly the answer's letters and no decoys, so it was a jigsaw rather than
recall. It was removed; arranging *words* into a sentence does the real job.

Not yet implemented: word matching, speaking.

### Languages with a standard spelling, and languages not yet open

Spanish, Italian, German, French, Navajo, Quechua and Zulu are written in their own Latin
spelling, not romanized, so `TargetLanguage.hasStandardSpelling` sends typed
answers to letter-based judging: exact spelling is right, a missing accent is
a near miss, and `validate_courses.rb` holds them to the Latin block instead
of ASCII. Navajo, Cherokee, Quechua and Zulu are also `isSpoken == false`: no
ElevenLabs voice and no device voice, so no speak buttons and no listening
exercises.

Cherokee is taught in the phonetic spelling learners use (*osiyo*, *dohiju*),
judged on sound, with the syllabary riding above it from `word_scripts.json`.
It is a **partial draft**: 42 of the 85 First words and three short courses,
only what the draft could stand behind. `PARTIAL_DRAFTS` in
`validate_courses.rb` and `PicturePractice.offeredIn` account for the gaps;
`docs/review/cherokee.yaml` lists what a fluent speaker should check.

`TargetLanguage.isOpen` controls public availability, and `isStarter` marks a
language shown as "Preview" in the picker: drafted without a fluent speaker.
**Every language ships as soon as it has courses, reviewed or not** (decided
2027-01-02), so `isOpen` is true for all of them; a Preview label and
`docs/review/<language>.yaml` stand in for review. French, Navajo, Quechua
and Zulu got their remaining twelve courses on 2027-01-02 (French 6x9
questions like the full languages, the other three 5x8); French's new lines
are not recorded (`docs/stories/next-series-proposals.md` has its story). In debug builds, `isSelectable` lets testers
select these courses through the regular picker. Draft language preferences
stay on the device. Test starter courses with `test/starter_courses_test.dart`.

### Typed answers are judged on the word, not the spelling

Romanized Indian languages have no single correct spelling — *dhanyavaad*,
*danyavad* and *dhanyavad* are one word written by three people — so an exact
match tests typing rather than language. `lib/core/answer_similarity.dart` is
the single gate, in two layers:

1. `romanizationKey` folds the spellings that stand for one sound (aspirates,
   doubled letters, vowel length, `v`/`w`, Tamil's `zh`). Equal keys mean the
   same answer, and the learner is told nothing — they did not misspell it.
2. Anything left is measured: bigram cosine **and** a length-scaled edit
   budget, both of which must pass. A key under five characters gets no
   budget at all, because in a short word one substitution is usually a
   different word.

The dictionary argument is the safety gate and matters more than the
thresholds: a typed word the language actually teaches, with a meaning of its
own, is never accepted as a misspelling of another. *mane* (house) must not
swallow *mana* (mind). Anything that judges typed input must go through
`judgeTypedAnswer`, and `test/answer_similarity_test.dart` is where minimal
pairs go — over-accepting is worse than being strict.

### Tooling

```bash
ruby tool/validate_courses.rb             # schema, counts, answers, dictionary coverage
ruby tool/validate_courses.rb tamil       # one language
ruby tool/extract_vocabulary.rb tamil     # words used in lessons with no gloss yet
ruby tool/normalize_titles.rb --apply     # level titles to sentence case
ruby tool/generate_manifests.rb           # regenerate every manifest.json (and the palette)
ruby tool/generate_emblems.rb             # regenerate the language-picker emblems
ruby tool/find_untranslated_glosses.rb    # entries whose gloss is just the word again
ruby tool/fetch_vocab_art.rb              # fetch missing First words pictures
ruby tool/render_course_audio.rb check    # every line lessons speak has native script
ruby tool/draft_script.rb missing nepali  # lesson words with no script entry yet
ruby tool/course_audio_cdn.rb status      # recorded lesson audio, per language
flutter test test/course_repository_test.dart
```

### Stories: YAML in, JSON out, audio on Cloudflare

The illustrated story series (learners see it as "Katha") is **written in `stories/<series>/`** as
YAML: a screenplay per episode (`script.yaml`), one file per language with one
row per word, and a series file for the cast and the cue library. Format:
[`stories/README.md`](stories/README.md).

- `ruby tool/story_build.rb` compiles it into `assets/stories/<series>/<episode>/`.
  That JSON is **gitignored**. Run the build before `flutter test`/`build`
  (`./deploy` does). Never edit the JSON; the next build overwrites it.
- Recording paths and word timings are **not in the YAML**. The recorder writes
  them to `stories/<series>/recordings/<lang>/<episode>.yaml` (one row per line:
  fingerprint, then each word's start-end ms), and the build merges them in.
  Voices and model settings are in `stories/<series>/voices.yaml`.
- **The MP3s are not in git.** Each language has its own Cloudflare Pages site
  (`katha-audio-<lang>.pages.dev`). `ruby tool/story_audio_site.rb push` uploads what
  changed, and `pull` restores a checkout. A deploy replaces the whole site, so
  push refuses to run from a checkout that is missing recordings.
- Demo videos for the README live on a third Pages project, `varnamala-media`:
  `media/index.yaml` lists them (in git), the files are not, and
  `ruby tool/media_cdn.rb push|pull` moves them.
- The reader streams from the CDN through `StoryVoice`
  (`lib/views/story/voice/`). It prefetches the next lines into memory and
  drives highlights, cues and lips from the audio element's own `currentTime`,
  never from a timer started at `play()`. That way a line that buffers cannot
  fall out of sync.

### One series per language, recorded a scene at a time

Each language gets **its own city and its own newcomer**, not Dev translated.
Kannada and Hindi tell *Dev in the City* (`stories/dev-in-the-city/`),
Tamil tells *Riya in Chennai* (`stories/riya-in-chennai/`), and Malayalam
tells *Meera in Kochi* (`stories/meera-in-kochi/`). Assamese tells *Kabir in
Guwahati*, Nepali *Maya in Kathmandu*, and Urdu *One Word a Day*
(`stories/ek-lafz-roz/`): Nikhil, a copywriter from Pune, learns Urdu from
Ameer Jafri, an invented Juhu poet. **Urdu stories and lessons are set in
India** (Mumbai, Bhopal, Lucknow), never Pakistan, and read by an Indian voice.
Spanish tells *Arjun en la Ciudad de México* (Coyoacán), German *Anu in
Hamburg* (Ottensen) and Italian *Rohan a Napoli* (the Quartieri Spagnoli),
written in each language's own spelling (`StorySpelling.asWritten`). Those six
have five episodes each (e01 on 2027-01-01, e02-e05 on 2027-01-02), drawn in Rive (`scene_guwahati.rml`,
`scene_kathmandu.rml`, `scene_mumbai.rml`, `scene_mexico.rml`,
`scene_hamburg.rml`, `scene_napoli.rml`) and recorded as scene takes. None
has had a native speaker's review yet. French
has a written episode (`stories/ishaan-a-lyon/`) but no series in the
catalogue yet.
A telling still being recorded goes in `StoryLanguages.heldBack`. The app maps a
telling to its series in `lib/courses/story/story_catalogue.dart`. A new
language means a new `StorySeries` there, plus its folder under `stories/`.

Scenes are recorded **as one continuous take each**, with ElevenLabs
text-to-dialogue. Recording lines one by one loses the tone between them, and
an argument stops sounding like one.

```bash
ruby tool/render_story_takes.rb --series riya-in-chennai --lang ta --episode s1e02 --dry-run
ruby tool/render_story_takes.rb --lang kn --episode s1e01 --retime   # re-measure, no credits
```

- A take is never cut. `stories/<series>/takes/<lang>/<episode>.yaml` says where
  each line starts and ends inside it. The reader plays the take straight
  through; replay and back seek within it.
- Word timings come from **forced alignment** (`ElevenLabs.align`), measured on
  the finished audio. The timings a generation reports about itself can be a
  second out, or stop partway. Each line boundary goes in the longest real
  pause between two lines' words.
- `tool/story_audio_site.rb push` uploads takes beside the line recordings, which stay
  as the fallback.
- New series use `eleven_v4` at stability 0.3 (chosen by ear over v3 on
  2026-12-18) with `gain_db: 6`, because v4 is quieter. Record one argument
  scene and have a person listen before recording a season.
- `ruby tool/check_story_takes.rb --series meera-in-kochi --lang ml` transcribes
  the takes and reports any whose words differ from the script.
- Tap-to-hear word recordings are trimmed of ElevenLabs' trailing silence
  (`tool/lib/audio_tail.rb`): a tapped word pauses the story until it ends.

### Story code layout

```
lib/domain/story/        freezed models, one per file; barrel: domain/story.dart
lib/courses/story/       catalogue, languages, audio addresses, episode, repository
lib/views/story/
  reader/                StoryReaderPage -> StoryReaderController (ChangeNotifier)
                         -> StoryLinePerformance (plays one line); widgets/ per part
  shelf/                 the Stories tab
  voice/                 StoryVoice: CDN audio, prefetch, iOS unlock
  scene/
    rive/                  every panel: StoryRiveCast runs it (cues, lips, bubbles),
                           one part file per series for its sets and props
    engine/                palette, mouth shapes, lip track, StorySpeaker
    bubbles/               the picture-bubble icons, drawn in code
    story_stage.dart       what the reader asks of a panel
```

**Rive characters.** `assets/rive/story_cast.riv` is exported from
`~/Work/characters` (`rive . --publish=local --output-dir=<dir>`, needs `rive
login`; each export counts against the plan's 50 a month). Every series is
drawn in Rive: the Flame scenes and their Dart characters were deleted on
2026-12-28, so there is no fallback, and a set or pose the cast lacks has to be
drawn in `~/Work/characters` and exported. Artboard names are global across the
RML files; two with one name collide silently. `story_rive_turns.dart`
decides who faces whom on each line, and `StoryRide` moves the street while
somebody rides in the auto. The recordings play on the
web only, so check a Rive change in a web build as well as in tests.

**Lip sync.** Anything with a mouth implements `StorySpeaker`. `StoryLipTrack`
turns a line's word timings and roman spelling into mouth shapes
(`StoryMouth`), which `StoryLinePerformance` plays on the recording's own
clock. With no recording the mouth moves by itself.

Two tests guard the art. `test/story_panels_render_test.dart` draws every
panel of every episode, and `test/story_bubble_icons_test.dart` draws every
bubble icon. With `STORY_SNAPSHOTS=<dir>` they save PNGs: take a set before a
refactor and another after, then compare them byte for byte.

`PILOT_COURSES` in `tool/validate_courses.rb` lists courses still rolling out
language by language — a missing one warns instead of failing the build. Empty
it once every language has a `words.json`.

---

## Development Commands

```bash
# Install dependencies
flutter pub get

# Generate code (routes, freezed, json_serializable)
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run

# Run on specific device
flutter run -d chrome
flutter run -d ios
flutter run -d android

# Clean build
flutter clean && flutter pub get && flutter pub run build_runner build --delete-conflicting-outputs
```

---

## Key Files Reference

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point, Firebase init |
| `lib/views/app.dart` | Root widget with providers |
| `lib/routing/routing.dart` | Auto Route configuration |
| `lib/di/injection.dart` | GetIt DI setup |
| `lib/service/locator.dart` | AppPrefs, preferences |
| `lib/core/responsive.dart` | Breakpoints, content-width caps, `ContentBounds` |
| `lib/views/theme_palette.dart` | The ten palettes, `VarnamalaColors`, `buildAppTheme` |
| `lib/application/game_provider.dart` | Score/streak logic |
| `lib/domain/course/course.dart` | Course/Level/Question models |
| `lib/courses/course_repository.dart` | Loads course JSON from assets, caches per language |
| `lib/courses/word_dictionary.dart` | Word-tap gloss lookup |
| `lib/courses/concept_catalogue.dart` | The 85 shared word-course concepts and their pictures |
| `lib/core/answer_similarity.dart` | Judges a typed answer on the word, not its spelling |
| `lib/application/lesson/course_exercise_factory.dart` | Sentence courses -> interactions |
| `lib/application/lesson/vocabulary_exercise_factory.dart` | `words.json` -> picture interactions |
| `lib/views/courses/course_tree.dart` | The path, and which courses are unlocked |
| `lib/views/lesson/exercises/exercise_evaluation.dart` | The verdict an exercise view paints onto its own answer |
| `assets/courses/<language>/` | Lesson content (see `docs/course-authoring.md`) |

---

## Firebase Security Rules (Recommended)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Leaderboard - all authenticated users can read
    match /users/{userId} {
      allow read: if request.auth != null;
    }
    
    // Leagues collection
    match /leagues/{leagueId} {
      allow read: if request.auth != null;
      allow write: if false; // Only cloud functions
    }
  }
}
```

---

## Agents Available

### Flutter/Firebase Expert
Location: `.claude/agents/FLUTTER_FIREBASE_EXPERT.md`
- Architecture guidance
- Firebase implementation
- State management patterns
- Performance optimization

### Course Generator Agent
Location: `.claude/agents/COURSE_GENERATOR_AGENT.md`
- Generate new language courses
- Create question sets
- Validate course structure
- Subject matter expertise for languages

---

## Contributing

1. Follow existing code patterns
2. Run `build_runner` after model changes
3. Test on both iOS and Android
4. Ensure Firebase rules are considered
5. Use the theming guidelines for UI consistency

