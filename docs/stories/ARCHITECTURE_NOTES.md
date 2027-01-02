# Katha — Architecture Notes (Phase 0 audit)

What Varnamala is today, as it bears on Katha. Written before Slice 1; the
last section records what Slice 1 then added.

## 1. Stack

- **Flutter 3.50 / Dart 3.14**, one codebase. Ships to web (Firebase Hosting,
  `build/web`, built with `flutter build web --wasm --release`), Android and
  iOS. Many learners use the web build installed as a PWA.
- Provider + ChangeNotifier for state, GetIt + Injectable for wiring, Freezed
  for models, **auto_route** for navigation. A test
  (`test/navigation_policy_test.dart`) forbids raw `Navigator` calls in `lib/`.
- Code generation: `flutter pub run build_runner build`. Use Flutter's
  bundled Dart; a system `dart` older than 3.14 fails version solving.
- **Web rendering matters.** On the web any frame that paints redraws the
  whole screen, and WebKit (all of iOS) runs the JavaScript + CanvasKit build,
  not Wasm. Anything that animates forever makes iPhones janky. Katha's scene
  must go idle when nothing moves (see §10).

## 2. The 13 languages

Defined in `lib/core/enums.dart` (`TargetLanguage`): Kannada, Tamil, Telugu,
Malayalam, Hindi, Bengali, Odia, Nepali, Assamese, Gujarati, Marathi, **Urdu**,
Sanskrit. Display names and regions are in `lib/core/language_info.dart`.

- The enum uses English names, not BCP-47 codes. Speech locales (`kn-IN`,
  `hi-IN` ...) are in `TargetLanguageSpeech`. Katha tellings use BCP-47
  (`kn`, `hi`); the one mapping lives in
  `lib/courses/story/story_repository.dart` (`storyLanguages`).
- **Lessons are romanized today.** Native script appears only in alphabet
  practice. Katha's "English letters only" rule matches the app.
- The vision doc lists Punjabi; Varnamala does not teach it. It does teach
  Nepali, Sanskrit and Urdu.
- **Urdu is one of the 13**, so the spec's warning applies: its roman form
  must be authored from speech, not derived from the script.

## 3. Routing

`lib/routing/routing.dart`. Lab and demo screens (`/showcase`, `/league-lab`,
`/interactive-lab`) are unguarded routes; learner screens sit behind an auth
guard and a language guard. Home is five tabs driven by `homeDestinations`
(bottom bar on phones, rail on wide windows). A Katha shelf would be either a
sixth destination or an entry on the Practice tab. That is a product decision
for Phase 2.

## 4. State, progress and known vocabulary

- Auth: Firebase Auth with Google Sign-In.
- Progress is **local**, in `streaming_shared_preferences`, keyed per language
  and course (`InteractiveCourseProgress`). XP, streak, league and gems are in
  Firestore under `users/{uid}`.
- **There is no learned-vocabulary store.** Nothing records which words a
  learner knows. Phase 6's coverage number cannot read one; it has to be
  derived (completed course levels → the words those levels teach, via each
  language's `dictionary.json` and `words.json`) or Katha has to start its own
  per-language exposure counts. This is the biggest gap against the plan.

## 5. Audio

- `SpeechService` (`lib/service/speech_service.dart`) wraps `flutter_tts`,
  picks a voice per language per utterance, and exposes `hasNativeVoice`.
  Katha speaks the native-script `n` field through it, and stays silent when
  the device has no voice for the language.
- `AudioController` plays the short answer sounds (`audioplayers`). No ambient
  or music playback exists yet.
- On the web, speech needs a user tap first, so a scene cannot start talking
  on load.

## 6. Styling

`lib/views/theme_palette.dart`: six palettes, each light and dark, derived
from hue relationships; widgets read `context.app*` and never hardcode
colour. `ContentBounds` (`lib/core/responsive.dart`) keeps screens to a
phone-width column. Fonts come from `google_fonts` at runtime (Nunito);
nothing is bundled. Literata is available the same way.

## 7. Transliteration

None. `lib/core/answer_similarity.dart` folds romanized spellings to compare
typed answers, which is matching, not transliteration. The plan's native →
roman pipeline (Phase 7) starts from nothing.

## 8. Tests and CI

About 30 test files under `test/`, run with `flutter test`. Course content is
checked by `ruby tool/validate_courses.rb`. **CI does not run either**: the
only workflows are a release tagger and a Discord notifier. The plan's
"validator runs in CI" (Phase 1) needs a workflow to be created first.

## 9. Flame and assets

Flame was not a dependency; Slice 1 added `flame ^1.38.2`. It was removed
again on 2026-12-28, once every series was drawn in Rive
(`lib/views/story/scene/rive/`, cast exported from `~/Work/characters`). SVGs load through
`flutter_svg`, PNGs through `Image.asset`, and course JSON through
`rootBundle`. Asset folders are declared one by one in `pubspec.yaml`.

## 10. What Slice 1 added

| Where | What |
|---|---|
| `assets/stories/dev-in-the-city/s1e01/` | The sample scene and the Kannada and Hindi tellings |
| `lib/domain/story/` | `StoryScene`, `StoryTelling`: plain models, a light fit check, punctuation and casual spelling derived from the data |
| `lib/courses/story/story_repository.dart` | Minimal loader |
| `lib/views/story/scene/` | The Flame scene: palette, cut-out rig, face set, move library, street, auto, meter, picture bubbles |
| `lib/views/story/` | The lab page and the spotlight text |
| `/katha-lab` | Hidden route; `?lang=hi` reads the Hindi telling |

Decisions taken in Slice 1 that later phases inherit:

- **All art is drawn in code.** kenney.nl refuses automated downloads (HTTP
  403), so the plan's fallback applied: characters, street, auto and meter are
  Dart canvas drawing in one flat style. No third-party art is in the repo.
- **The engine sleeps.** `StoryPanelGame` pauses itself whenever no move,
  glow or blink is running, and wakes for exactly as long as one lasts. Idle
  blinks are a timer plus two frames, not a loop.
- **Picture bubbles live in the scene file** (`beats[].bubble`), because they
  hold only icons and digits and so are language-neutral.
- **Cue `ms` is a floor.** A move runs at least as long as it needs to be
  read; a 450 ms wave is a twitch.
- **Word timing is estimated** from word length until Phase 3 brings real
  timings.
