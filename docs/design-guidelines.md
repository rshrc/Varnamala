# Lagoon and Orbit

Choose Lagoon or Orbit from the palette icon on Welcome, Showcase or the learning path, or from Settings → Theme. Lagoon starts light and Orbit starts dark. Settings → Brightness supports system, light or dark for either. Older theme IDs fall back to Lagoon and retain the stored brightness.

## Shared Flutter rules

- Import `package:words625/views/theme.dart`. Read Material colors and typography from `Theme.of(context)` and non-Material roles from `context.appColors`. Define changes once in `buildAppTheme` in `theme_palette.dart`, exported by `theme.dart`. Use `VarnamalaColors.copyWith` and `lerp` for new extension roles.
- Riverpod is active. The compatibility `ThemeProvider` uses the same `AppPalette`, `PrefsConstants.themePalette`, `PrefsConstants.themeMode` and theme builder. Use `applyPreset` for an explicit preset selection. Use `setThemeMode` for brightness alone. Keep reads and writes out of page layouts.
- Use `Scaffold`, `SafeArea` and `ContentBounds`. Keep scrollable content flexible, with 20 logical pixels around lessons and 10–12 between choices. Constrain the reading column on desktop. Let labels wrap at large text sizes.
- Use `FilledButton` for the primary action, `TextButton` for secondary links, `IconButton` with a tooltip for audio and utilities, `Card` with `InkWell` for selectable content, and `NavigationBar` for compact navigation. Reuse the existing home destinations. Use at least 48 logical pixels for action targets.
- A press is a light tint from the theme, and buttons sink. Don't bring back Material's ripple: on a dark card it reads as a flash. The home bars never hide.
- Keep headings in the headline styles, course names and answers in title styles, supporting text in body or label styles. Use `onSurfaceVariant` for secondary text. Reserve success and danger for results. Pair them with icons and a spoken verdict. Keep the submit action anchored while the exercise scrolls.
- Keep Google’s web button, lesson engine, progress, unlock rules and speech services intact. No sign-in state or answer logic belongs to a palette.

## Buttons, cards and type

Everything you can press stands on a solid lower edge. The themes do this, so most widgets need no styling of their own.

- Buttons: `FilledButton` for the main action, `OutlinedButton` beside it, and `style: compactButton` inside a card. Labels are in sentence case. Do not add another button package.
- Cards: a plain `Card` is already raised. When a card is selected or carries a verdict, use `context.appCardShape(accent: ...)` with `context.appTint(accent)`. In a `Container`, put the shape in a `ShapeDecoration`. Drop targets and notes stay flat, because you do not press them.
- Type: Nunito is bundled in `assets/fonts` (500, 700, 800, 900). Use the text theme. Do not load it at runtime with `google_fonts`.

Before writing a new widget, look in `lib/views/widgets`:

| Widget | Use |
| --- | --- |
| `SceneHero` | Scenery with Maya at the top of a full page: Welcome, Match Madness, lesson complete |
| `ScenePanel` | A short introduction at the top of a tab |
| `SectionTitle` | The heading above a group of cards |
| `ActionCard` | A card with an icon, a title and a button, chevron or progress bar |
| `StatArt` | The drawings for XP, streak, gems, hearts and accuracy. Use these, never a stock star or diamond |
| `StatTile`, `StatRow` | Numbers worth showing off. `StatTile.art` takes a `StatArt` |
| `StatCount` | A live total in an app bar |
| `LeagueShield` | A league's crest. Metals and stones keep their colour in both themes |
| `LeaguePodium`, `LeagueBoard` | The top three on their steps, and everyone else in one list |
| `Identicon` | A learner's avatar: a rangoli drawn from their avatar seed |
| `HomeDestination.icon` | The coloured drawings for the six tabs, in the bottom bar and the side rail |
| `LabelledProgress` | A bar with `35 / 100` beside it |
| `IconTile` | An icon on a soft square of its own colour |

Colour:

- `appSuccess`, `appDanger` and `appWarning` are picked by hand and shared by both palettes. Do not derive them from one lightness: gold turns brown and red turns brick.
- `context.appTint(accent)` is a soft fill, `context.appFill(accent)` is a solid one that carries a white label in light mode.
- In dark mode do not tint a card with a warm colour, because over navy it turns brown. Keep the card plain and colour its edge, as `StatTile` does.
- Gold, silver and bronze are for small things: a ring, a medal, a crown. Never fill a row or a card with them.
- A list of people is one card with dividers, not a card for each person. Tint only the learner's own row.
- After an answer is checked, `VerdictBand` colours the foot of the lesson and `AnswerCard` teaches the right answer: its sound, its meaning and its script.

Language tiles in `assets/emblems` show a letter of the script, outlined from the Baloo 2 family (SIL Open Font License) with `hb-view --output-format=svg`.

In the story reader, restyle only what surrounds the picture: `reader/story_reader_view.dart`, `reader/widgets` and `shelf`. The scenes, reader timing and voice code are frozen; see `AGENTS.md`.

## Two visual directions

| Surface | Lagoon | Orbit |
| --- | --- | --- |
| Signature | White, marine ink, blue #1765EC | Midnight #151733, lavender #BFB0FF |
| Welcome | Coastal panorama and Maya | Planetary rings and Maya |
| Path | Your islands. Sandy bases, palms and course landmarks | Your galaxy. Ringed planets, moons and stars only |
| Short vocabulary | Full-width rows | Two cards across when labels, width and text scale permit |
| Longer answers | Single column | Single column |

Use `AppScene` for the illustration family. Never infer the scene from brightness. Use `CourseStop` for the illustrated paths, keeping the actions in `CourseNode`. Keep the same alternating route and progress data in both. New space art should fit a 176 × 132 SVG view box with a clear silhouette on both backgrounds. The path stays quiet during reading. Maya greets once and rests. Respect reduced motion.

Use `ExerciseChoiceTile` for text choices, including the quick demo. Keep hearing an option separate from selecting it. Orbit falls back to rows for long words, narrow layouts or larger text. For Kannada and Tamil, regenerate native word labels with `ruby tool/word_scripts.rb` when the reviewed recordings’ word lists change. Other languages retain their existing spellings.

## Review before shipping

Run `flutter test test/theme_contrast_test.dart test/theme_transition_test.dart test/theme_notifier_test.dart test/illustrated_path_test.dart test/vocabulary_lesson_test.dart`. Check both presets in both brightness modes. Try a small phone, larger text and a desktop window. Check the correct, incorrect, revealed, locked, completed and disabled states. Restart to verify persistence.


### Welcome and pronunciation

All palettes use the illustrated welcome and the line “Learn languages for free”.
Use the coastal scene for Lagoon, and the sky for Orbit.
Keep the illustration centered on the question axis. When the learner chooses
a word, put pronunciation on each answer. When the prompt needs playback,
group Listen and Slow beneath the prompt and allow them to wrap together.
Check the first visit, selection and feedback at phone widths down to 320 px.

### Motion

Use the shared flutter_animate effects in lib/views/app_motion.dart for both themes.
The current landmark and new prompts rise 7 logical pixels once. Stagger related
elements by at most 80 ms. Keep controls usable from the first frame.
Use emphasis on small state changes such as a selected answer. Reserve the
larger spring for earned rewards. Key transitions to the event so a rebuild
does not replay them. Respect MediaQuery.disableAnimationsOf and leave Maya’s
greeting and idle expressions to Rive.
