# Agent rules for Varnamala

Read `CLAUDE.md` first: it is the project guide (architecture, courses, story
stories, audio, deploys). This file adds the rules any coding agent must keep.
The most important are the story animation rules below. The stories are drawn
and animated entirely in code, and a "harmless" refactor breaks them in ways
no compiler notices.

## Never lose work

- The working tree carries a lot of uncommitted work. **Never run**
  `git checkout .`, `git checkout -- <path>`, `git restore`, `git stash`,
  `git reset --hard`, or `git clean`. If you need a clean tree, stop and ask.
- Commit only when the user asks. Never push to GitHub unless asked.
- A full copy of the tree as of 2026-12-08 is at
  `~/Work/Varnamala-snapshots/2026-12-08-before-codex/repo/`.

## Story animations: do not break them

The animated stories live under `lib/views/story/`. Treat these as **frozen**
unless your task is explicitly about that piece of art or playback:

| Path | What it is | Why it is fragile |
|---|---|---|
| `scene/engine/**` | rig, limbs, face, moves, actors, idle bits | every character and move in every episode depends on it |
| `scene/story_panel_game.dart` | runs a panel: cues, lips, bubbles, sleep/wake | timing of everything on screen |
| `scene/staging/**` | who stands where, which prop goes where | positions tuned by eye, panel by panel |
| `scene/characters/**`, `sets/**`, `props/**`, `effects/**`, `bubbles/**` | the drawings | coordinates are hand-tuned art |
| `reader/story_line_performance.dart`, `reader/story_reader_controller.dart`, `voice/**` | plays a scene's single audio take, line by line, with speed, word-tap pause and resume | sync depends on the audio element's own `currentTime`, never on timers |

Rules:

1. **Do not refactor, rename, reformat, "simplify" or reorder** anything in
   those paths. Not even constants or magic numbers: they are art.
2. **Never run `dart format` on a directory**, and never run `dart fix --apply`.
   Format only the files you changed (`dart format path/to/file.dart`). The
   formatter version here rewraps untouched files.
3. If your task does need to touch them, prove the pictures did not change.
   Render every panel and compare with the baseline, byte for byte:

   ```bash
   STORY_SNAPSHOTS=/tmp/story-after flutter test test/story_panels_render_test.dart
   diff -rq ~/Work/Varnamala-snapshots/2026-12-08-before-codex/panels /tmp/story-after
   ```

   Rendering is deterministic, so any difference is a real change. Only the
   panels your task meant to change may differ. Say which, and why.
4. Never edit generated or recorded data by hand:
   - `assets/stories/**` JSON: run `ruby tool/story_build.rb`.
   - `stories/*/takes/**` and `stories/*/recordings/**`: written by the recorders.
   - `*.g.dart` / `*.freezed.dart`: run
     `flutter pub run build_runner build --delete-conflicting-outputs`.
     Use Flutter's Dart: the standalone `dart` is too old for this project.

## Checks before you say you are done

```bash
ruby tool/story_build.rb --check
flutter test test/story_content_test.dart test/story_panels_render_test.dart \
  test/story_beats_play_test.dart test/story_bubble_icons_test.dart test/story_shelf_test.dart
flutter test                     # whole suite
```

Baseline on 2026-12-08: **343 pass, 2 fail**. The two failures predate this
work: `language_choice_page_test.dart` and `responsive_layout_test.dart` (no
AutoRouter in their widget tree). Do not chase them unless asked. Anything
else that fails is yours.

## Money, keys, and the outside world

- **ElevenLabs costs real credits.** Never run a recorder (`render_story_takes.rb`,
  `render_story_audio.rb`, `render_course_audio.rb`) without `--dry-run` unless
  the user has asked for that recording and its cost in this session.
- **Never deploy or push audio** (`tool/story_audio_site.rb push`, `tool/course_audio_cdn.rb push`,
  `./deploy`, `firebase deploy`) unless the user asks. When asked, the order is
  always audio first, then the app. Otherwise stories point at files that do
  not exist yet, and fall back to the robot voice.
- Keys live in `sound_key.sh` (`SOUND_KEY`) and `cloudflare.sh` (`CLOUDFLARE_TOKEN`),
  both gitignored. Source them for a command; never print, copy or commit them.
- Never open a browser, app or file on the user's Mac (`open`, etc.). Give the
  path instead.
- Headless browser tests must be **silent**. Before every page load, stub
  `speechSynthesis.speak`, because macOS plays it on the speakers even from
  headless Chrome:
  `await page.addInitScript(() => { speechSynthesis.speak = (u) => setTimeout(() => u.dispatchEvent(new Event('end')), 400); });`
  Never run the macOS `say` command without `-o file`.

## House style

- Repo tooling and one-off scripts in **Ruby**, not Python.
- Data the user edits is **YAML**, small files, one line per record.
- Dart: freezed models, one class per file, controllers kept apart from widgets.
- Never hardcode a colour in an app widget (see "Colour Themes" in `CLAUDE.md`).
  The story drawings use the fixed `StoryInk` palette instead.
