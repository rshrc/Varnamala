# Katha — Build Plan (for Claude Code)

**How to use this:**
1. Copy the `katha/` folder into the Varnamala repo at `docs/stories/`.
2. In Claude Code (VSCode), paste **Prompt 0** below.
3. Then run one phase at a time. Each phase ends with a **checkpoint**: Claude Code stops, summarises, and waits for your OK.

Impact levels: **S** = small/contained · **M** = moderate, touches a few modules · **L** = significant; Claude Code must write a plan and get approval before coding.

---

## Prompt 0: paste first, every new session

```
You are working on Varnamala (open-source Indian-language learning app, 13 languages).
We are adding "Katha": an illustrated, animated, romanized story reader.
Read docs/stories/01-VISION.md, 02-CONTENT-SPEC.md, 03-BUILD-PLAN.md and docs/stories/sample/*.

Working rules:
- Do ONLY the phase I name. Do not touch code outside its scope without asking.
- Before coding, restate the phase scope in 3-5 bullets and list files you'll create/modify.
- Label the change S / M / L. For L, write a plan and wait for my approval.
- Language-agnostic code ONLY: no language-specific logic in components; it lives in content/katha/lang/<lang>/ data files.
- No streaks, XP, hearts, points, or push notifications. (Varnamala's philosophy.)
- Every new asset must be added to ASSETS_LICENSES.md (CC0/CC-BY/OFL only; never CC-BY-SA or NC).
- Respect prefers-reduced-motion everywhere.
- English letters only on screen. Native script stays in data, never rendered.
- Free tools only: Flutter + Flame, cutout animation in code. No Rive, no Godot, no paid editors.
- Mute test: every scene must be understandable with text hidden and sound off.
- NO HUMAN STEPS. Never ask me to draw, record, or find a reviewer. Any art Kenney lacks, you draw yourself as SVG code in the same flat style, render it to PNG, look at it, and fix it until it matches. Voice is device text-to-speech reading the native-script field.
- At the end of the phase: summary, what's done vs remaining, how to test it, edge cases, then STOP.
```

---

## Phase 0: Repo audit (S, no code changes)

**Goal:** understand Varnamala before touching it.

**Prompt:**
```
Phase 0. Audit the repo and write docs/stories/ARCHITECTURE_NOTES.md covering:
1. Stack (framework, language, build, how it ships to web/PWA/Android/iOS).
2. The 13 languages: where they're defined, their codes, scripts, and whether native script or roman is used today.
3. Routing/navigation: where a new "Katha" tab/section would plug in.
4. State & persistence: where user progress and learned/known vocabulary are stored (per language?), local vs server, auth (Google Sign-In).
5. Audio: any existing audio playback utilities.
6. Styling system, theme tokens, fonts currently loaded.
7. Existing transliteration/romanization code, if any.
8. Test setup and CI.
9. Confirm the app is Flutter, its version, and whether Flame is already a dependency. Note how SVG/PNG assets are loaded today.
No code changes. STOP after writing the file.
```

**Checkpoint:** you read the notes and confirm the language list.

---

## Slice 1: ONE panel, in Kannada (M) — **build this first, then stop**

Everything after this slice is the mega plan. Nothing else gets built until this one panel feels good.

**The panel:** the auto haggle (`p2`, beats `b04`–`b10` of the sample episode). Dev waves down Raju, Raju asks 150, Dev says "meter", Raju says it's broken, they settle on 120.

**Deliverables**
- A hidden dev route that opens this one panel. No shelf, no progress saving, no other passes.
- Flame scene: a street backdrop from recoloured Kenney pieces, plus an auto. Dev and Raju as **Kenney cutout characters** (separate limb sprites), recoloured, with Indian clothes.
- Before coding: list which Kenney packs you'll use and check how many face expressions they include. If there's no shock / smug / happy face, say so and propose a small face set to draw.
- Download assets from kenney.nl only, and log each pack in `ASSETS_LICENSES.md`.
- Moves needed (only these): `wave`, `nod`, `hold_up_fingers`, `shrug`, `eyes_wide`, `laugh`, `sigh_nod`, `tap_glow` (meter), `blink` (idle).
- Text below the scene, in English letters, read from `kn.telling.json`. Tap to advance beats.
- **Spotlight:** current sentence bright, others faded, band behind the current chunk.
- **Living illustration:** each beat fires its cues; tapping a linked word (`miiTar`) glows its object.
- **Mute mode toggle:** hides all text and shows picture bubbles (rupee "150", broken meter, "120").
- Audio: device text-to-speech (`flutter_tts` or what the app already uses) speaking each line's native-script `n` field in Kannada. If the device has no Kannada voice, stay silent without errors.
- Draw in SVG code yourself: the auto-rickshaw, the meter, Indian clothes for Dev and Raju, and the face set (neutral, happy, shock, smug). Render each to PNG beside a Kenney piece and compare before using it.
- If Kenney downloads fail, draw the characters and street in code too, in the same flat style.
- Loads the sample JSON directly. A minimal loader is enough; the full validator comes in Phase 1.

**Acceptance**
- **Mute test:** in mute mode, the story is obvious to you without reading anything.
- **Taste check:** you look at it and decide whether the Kenney look is good enough. If the faces are too plain, add the face set; if it still fails, try Open Peeps characters.
- Smooth on a mid-range Android phone.

**Checkpoint: STOP.** Send a screen recording. Decide go / rework / change art approach.

---

# The mega plan (after Slice 1 passes)

## Phase 1: Content format, schemas, validator (S–M)

**Deliverables**
- `content/katha/schema/scene.schema.json` and `telling.schema.json` (JSON Schema, following 02-CONTENT-SPEC).
- Move the sample episode into `content/katha/series/dev-in-the-city/s1e01/`.
- `scripts/story-validate` implementing all 10 checks in spec §4, with clear error messages.
- A typed Dart loader that returns `{scene, telling}` and derives casual spelling.
- Unit tests: a valid sample passes; broken fixtures (missing beat, bad cue, bad chunk, unknown fn) fail with the right message.
- The validator runs in CI.

**Acceptance:** `story-validate` passes on the sample and fails on each broken fixture.

**Checkpoint.**

---

## Phase 2: Static reader v0 (M)

**Deliverables**
- A "Katha" entry point, behind a feature flag (`story_enabled`), plus a route `/katha/:series/:episode/:lang`.
- Reader layout: illustration area (a static placeholder image per panel for now) above a text area.
- Text renders from tokens in roman (casual/precise toggle), using Literata at 20–22 px, line-height 1.6, max ~34ch.
- **Spotlight:** current sentence at full opacity, past at 45%, upcoming at 25%; the current chunk gets a paper-highlight band.
- Tap/next to advance beats; the panel changes when a beat's panel changes.
- Lens toggle (dev-only for now): tap a word for a gloss card; morphemes coloured by `fn` code.

**Acceptance**
- Ep 1 is fully readable in Kannada.
- Loading the Hindi sample works by changing only the URL, with zero code differences.
- Works on a 360 px-wide phone.
- No layout shift when spotlight or lens toggles.

**Checkpoint:** send screenshots.

---

## Phase 3: Audio + karaoke + timing tool (M)

**Deliverables**
- Beat audio playback with auto-advance (optional) and a 0.75× slow mode.
- Karaoke underline that **slides** between words (about a 120 ms ease) using token `t` timings, falling back to an even split across the clip if timings are missing.
- **Tap-along timing tool** (dev route `/story-tools/timing`): load a telling and its audio, then tap a key on each word while the clip plays. It writes `t` values into a downloadable JSON, with a fine-tune scrubber.
- Default voice is device text-to-speech. If a human recording exists for a beat, it's used instead.
- With text-to-speech, word timings come from the engine's word-progress callbacks where available; otherwise use the even split.

**Acceptance:** with timed tokens the underline is within about 80 ms of speech by ear; untimed tokens degrade gracefully.

**Checkpoint.**

---

## Phase 4: Full scene runtime in Flame (L, plan first)

Grows the Slice 1 scene code into the real thing.

**Deliverables**
- Scene renderer in **Flame**: 3 parallax layers, characters as cutout rigs with named parts (`head`, `arm_l`, `bag`…).
- **Move library:** about 15 named moves in code, shared by all characters. Each is a small function using Flame effects (rotate, move, scale).
- **Cue system:** fire `beat.on_start` / `on_end` cues; when a token with `cue` is spoken (karaoke) or tapped, fire that cue and glow the target. Linked words get a thin underline in the target's colour.
- **Mute mode** with picture bubbles, for every panel.
- Idle loops: blink at random every 4–7 s, steam, fan. All stop under reduced motion.
- Camera: pan and zoom between panels with parallax; preview keyframes.
- Ambient audio bed per panel with crossfade; one global mute.
- Performance budget: 60 fps on a mid-range Android phone; an episode's art is ≤ 1.5 MB; lazy-load the next panel.

**Acceptance**
- All three panels of Ep 1 play in Kannada.
- Raju shrugs on "maaDtilla" (Kannada) **and** on "kharaab" (Hindi), from the same scene file.
- Each panel passes the mute test.

**Checkpoint:** screen recording.

---

## Phase 5: The reading loop (M)

**Deliverables**
- Pass state machine: **Preview → Flow → Gist → Lens → Cliffhanger**.
  - *Flow:* glosses disabled (tap only replays audio). There's a subtle progress thread at the top; no numbers.
  - *Gist:* picture cards from `gist_cards`. Drag to order, or tap to pick. A miss shows the right order kindly, with no buzzer or red.
  - *Lens:* all tools on; a "Read again" framing.
  - *Cliffhanger:* freeze frame, the "Steal this line" card (with audio), the next-episode tease.
- Persist per user, per language, per episode: passes completed, last beat, and lemma exposures (increment on Flow completion).
- **Dev's room:** a simple screen showing collected mementos. Tapping one replays its beat in the current language.
- "Previously on…": a 3-panel recap before episode N > 1 (it reuses the previous episode's gist cards plus the target-language lines).

**Acceptance:** a fresh user can complete Ep 1 end-to-end in Hindi, then in Kannada, with independent progress per language. (Kannada first; Hindi uses the sample file to prove nothing is hard-coded.)

**Checkpoint.**

---

## Phase 6: Leveling + the Katha shelf (M)

**Deliverables**
- Coverage calculator: `known lemmas ∪ loan ∪ name` / total tokens, using Varnamala's existing known-vocab store (from the Phase 0 findings).
- Shelf UI per language, with three shelves: **Kids fables · Dev in the City · Shorts**. Each card shows the cover panel, title (roman), "You'll know ~84%", and status (new / in progress / read twice).
- Recommendation: highlight episodes in the 80–95% band; below 75%, gently suggest a fable first.
- **Polyglot shelf:** "Read Dev's story in another language". This shows the episodes the user finished in language A, available in language B.

**Acceptance:** coverage numbers match a hand calculation on the sample; the shelf works for Kannada and Hindi.

**Checkpoint.**

---

## Phase 7: Pilot content + art kit (content work; Claude Code assists with tooling)

**Deliverables**
- **Art kit v1:**
  - Dev, Raju, landlady, Priya and the boss as Kenney cutout characters with the Nagara kit clothes and face set.
  - 6 backgrounds: bus stand, street, PG door, PG room, chai stall, office.
  - Props: auto, meter, tumbler, bag.
  - Paper grain texture.
  - Everything logged in `ASSETS_LICENSES.md`.
- Episodes **s1e01–s1e03** in Kannada first, then Hindi. Claude Code writes the tellings. They ship marked **beta**, with a "Report a mistake" link that opens a prefilled GitHub issue.
- 2 kids' fables (original retellings of Panchatantra-style tales).
- Every panel passes the mute test before its text is polished.
- Claude Code helpers:
  - `story-new-episode` scaffolder.
  - Coverage report CLI.
  - A transliteration helper (native → precise roman, using a library plus `romanization.rules.json`), with output marked for human review.

**Checkpoint:** release to users as beta.

---

## Phase 8: Measure, polish, accessibility (M)

**Metrics** (privacy-respecting and local-first; opt-in if they're sent anywhere):
- Episode completion rate (Flow pass).
- Re-read rate (Lens completion / Flow completion). **Target ≥ 40%.**
- Next-episode start within 7 days. **Target ≥ 50%** with no notifications.
- Gist card accuracy, as a proxy for comprehension.

**Polish:**
- Screen-reader labels (the roman sentence plus gloss on demand).
- Font-size slider.
- High-contrast theme.
- Offline caching of the current and next episode (PWA).
- Lighthouse performance ≥ 85 on mobile.

**Go/no-go for scaling to 13 languages:** completion ≥ 60% and next-episode start ≥ 50% in Kannada.

**Scaling (after go):**
- Contributor guide: "Add your language to Katha" (writing a telling, review, recording voice).
- A tellings tracker table: episode × language × status.

---

## Phase 9: *Nagara* walk-around game, in Flame (later, L)

Only after Phase 8 says go. It's a screen inside the same Flutter app, with no second engine.

**Spike scope (2 weeks max):**
- One street; Dev walks; tap Raju to talk, using lines loaded from the existing telling JSON.
- Reuses the Phase 4 characters and move library.
- Reads known words and progress straight from the app.

**Go/no-go:** 5 of 8 playtesters want "one more conversation", and it stays smooth on a mid-range Android phone.

---

## Status tracker

| Phase | Impact | Status |
|---|---|---|
| 0 Repo audit | S | ☑ `ARCHITECTURE_NOTES.md` |
| **Slice 1: one panel, Kannada** | M | Built, at `/katha-lab`. Waiting on the checkpoint: go / rework / change art |
| 1 Format + validator | S–M | ☐ |
| 2 Static reader | M | ☐ |
| 3 Audio + karaoke + timing tool | M | ☐ |
| 4 Scene runtime (Flame) | L | ☐ |
| 5 Reading loop | M | ☐ |
| 6 Leveling + shelf | M | ☐ |
| 7 Pilot content + art kit | content | ☐ |
| 8 Measure + polish | M | ☐ |
| 9 Nagara game (Flame) | L | ☐ |

## Known risks

- **Language accuracy.** The tellings are AI-written and unreviewed, so some lines will be wrong or unnatural. The beta label and the "Report a mistake" link are how the community fixes them.
- **Machine voice quality** varies by phone and language. Some devices have no voice for some languages.
- **Code-drawn art is simple.** That's fine if the style stays flat and consistent; it breaks if pieces get detailed.
- **Romanization debates:** native speakers will argue about spellings. The decision rule is "the precise mode follows the spec; casual mode is for comfort", and the `n` field keeps us safe.
- **Coverage depends on Varnamala's vocab store.** If the store is thin for some languages, fall back to `loan` / `name` plus a per-level lemma list.
