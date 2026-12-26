# Katha — Content Spec

Every episode is **one scene file plus N telling files**, one telling per language. The engine never hard-codes a language.

```
content/katha/
  series/dev-in-the-city/
    s1e01/
      s1e01.scene.json          # language-neutral: panels, cues, beats, gist cards
      tellings/
        hi.telling.json         # Hindi text, tokens, audio refs
        kn.telling.json         # Kannada
        ta.telling.json         # …one per language
    audio/<lang>/s1e01-b01.mp3 …    # recorded lines (tool/render_story_audio.rb)
    audio/<lang>/words/            # one recording per word form, plus index.json
    voices.yaml (stories/)         # casting, model, delivery -> tag defaults
  assets/                       # shared art (SVG parts, backgrounds), sfx, ambient
  lang/<lang>/
    romanization.rules.json     # pronunciation → roman rules for that language
    grammar_functions.json      # which suffixes/particles map to which fn code
  schema/
    scene.schema.json
    telling.schema.json
  ASSETS_LICENSES.md
```

A worked example is in `sample/`: `s1e01.scene.json` plus a **Hindi** and a **Kannada** telling. That's one Indo-Aryan and one Dravidian language, so the format is proven on both families from day one.

---

## 1. Scene file (language-neutral)

| Field | Purpose |
|---|---|
| `id`, `series`, `level_hint` | Identity and target level |
| `preview` | Panel, duration, camera keyframes and ambient sound for the silent intro |
| `panels[]` | Background layers (for parallax), characters (`rig`, `pose`, `x`), props, `signboards` (text comes from the telling), ambient |
| `cast{}` | How each character sounds: `{"raju": {"gender": "male", "pitch": 0.84, "rate": 0.94}}`. Language-neutral, so one casting serves every telling. Characters get different device voices where the device has several for the language; where it has only one (usually a woman's), men are pitched down and pitch sets them apart |
| `cues{}` | Named scene actions: `"raju.shrug": {target, anim, ms, sfx?, then?}`. **This is the shared vocabulary between art and text.** `then` chains cues in time, `[{cue, after}]` in ms: a bowler's run-up, then the ball, the swing and the stumps, fired by one beat |
| `beats[]` | Ordered story moments: `id`, `panel`, `speaker`, `on_start[]` / `on_end[]` cues, `cliffhanger?`, `bubble?` |
| `beats[].delivery` | How the line is said: `calling`, `breezy`, `wary`, `firm`, `sly`, `shocked`, `amused`, `weary`, `stern`. The same in every language, so it lives in the scene. The reader maps it to a pitch and pace for the device voice (`lib/views/story/story_delivery.dart`) |
| `beats[].tags` | Optional direction for recorded voices: ElevenLabs v3 audio tags such as `whispers`, `sighs`, `shocked`. One tag directs the whole line; a list gives one per sentence and must match the sentence count in every telling. Sent with the text when recording, never shown. Without it, the line's `delivery` picks a default tag from `voices.yaml` |
| `beats[].bubble` | The picture bubble shown in mute mode: `{icons: [...], digits?}`. Icons and digits only, so it is language-neutral. Icons so far: `auto`, `question`, `rupee`, `meter`, `meter_broken`, `ok` |
| `gist_cards` | Picture cards for the Gist check (an order or pick task), referencing panel and cue frames |
| `memento` | The item added to Dev's room, plus the beat it replays |
| `steal_this_line_beat` | The beat whose line is the takeaway phrase |
| `next_tease_key` | String key; the text comes from each telling |

**Rule:** native script (`n`) is stored but never shown to learners; it's for reviewers, voice recorders and regenerating spellings.

**Rule:** a scene file contains **no human-language text** except IDs. Everything the learner reads comes from a telling.

## 2. Telling file (per language)

| Field | Purpose |
|---|---|
| `scene`, `lang` (BCP-47), `script` (ISO 15924: `Deva`, `Knda`, `Taml`, `Beng`, `Guru`, `Gujr`, `Orya`, `Telu`, `Mlym`, `Arab`…), `level` | Identity |
| `review.status` | `beta` (AI-written, unreviewed; ships with a "Report a mistake" link) or `approved` (a native speaker has checked it) |
| `strings{}` | Title, tease, signboard text, and the cast as `name.<character id>` (`name.raju`: "Raju Autowala"): `{n: native, r: roman, g: English gloss}` |
| `props_swap{}` | Optional per-language art swaps: `{"prop.breakfast": "prop.dosa"}` |
| `beats{ <beatId>: … }` | Must cover **every** beat in the scene. Each has `n` (full native sentence), `chunks`, `tokens`, `tr` (the line in natural English, shown faintly beneath it; the token glosses give the words, this gives the sense), and once recorded `audio`: the line's recording, relative to the series folder (`audio/kn/s1e01-b08.mp3`) |

### Token

```json
{
  "r": "nagarakke",            // roman, PRECISE mode (casual is derived)
  "n": "ನಗರಕ್ಕೆ",              // native script (source of truth)
  "l": "nagara",               // lemma → known-word lookup + coverage
  "g": "to the city",          // English gloss (Lens pass only)
  "m": [                       // optional morphemes for the grammar lens
    { "r": "nagara" },
    { "r": "kke", "fn": "DIR" }
  ],
  "fn": "LOC",                 // optional: whole-token function (e.g. Hindi postposition "me~")
  "cue": "dev.arrive",         // optional: scene cue fired / glowed on this word
  "loan": true,                // optional: English loanword → counts as known
  "name": true,                // optional: proper noun → counts as known, no gloss
  "t": [1200, 1680]            // optional: when the word is spoken in the line's recording, in ms (written by the recorder)
}
```

- `chunks`: arrays of token indices that form phrase chunks for the spotlight band. They must cover all tokens in order.
- **Punctuation is not tokenised.** The renderer takes it from `n` and the roman sentence is rebuilt from tokens. (Phase 1 decides whether we store a `roman_sentence` with punctuation. Recommendation: derive it.)

### Grammar function codes (shared across all languages)

`DIR` to/towards · `LOC` in/at · `GEN` of/'s · `ACC` object marker · `INS` with/by · `ABL` from · `PL` plural · `PAST` · `PERF` · `PROG` · `FUT` · `PRES.*` · `NEG` · `Q` question · `IMP` / `IMP.HON` imperative · `HON` honorific · person/number tags like `3SG.M`

Each code maps to **one colour from the palette**, the same in every language. The meaning of each code is documented once, with per-language examples in `lang/<lang>/grammar_functions.json`.

## 3. Romanization (one scheme for every language)

The precise mode is stored and casual mode is derived at render time.

| Sound | Precise | Casual | Example |
|---|---|---|---|
| Long vowels | `aa ii uu` | same | *aayaa*, *nuuru* |
| e / o | Dravidian: `e`/`ee`, `o`/`oo` (short/long are distinct). Indo-Aryan: `e`, `o` | same | Kn *beeku*, Hi *mahiine* |
| Retroflex | `T Th D Dh N L` | lower-case | *doDDa* → *dodda* |
| Aspirates | `kh gh chh jh th dh ph bh` | same | *bhaiyaa* |
| Sibilants | `sh` (श/ಶ) and `Sh` (ष/ಷ) | `sh` | |
| Nasalisation | `~` after the vowel | drop `~` and add `n` | *me~* → *mein*, *chale~ge* → *chalenge* |
| Anusvara before a consonant | assimilated nasal (`m`/`n`) | same | *tumbaa*, *gaandhi* |

**Per-language pronunciation rules** live in `lang/<lang>/romanization.rules.json`. Examples:
- Hindi/Urdu schwa deletion (*kamal*, not *kamala*).
- The Bengali/Assamese inherent vowel is `o` (*kotha*).
- Odia keeps the final `a`.
- Tamil voicing depends on position (*kadai* → spoken *kaDai* vs written).
- Malayalam chillu letters.
- Colloquial contractions (Kannada *maaDtilla*, Marathi *kartoy*).

**Pipeline:** native text → transliteration library → per-language rules → human review. The `n` field is always kept, so a scheme change means a re-run, not a rewrite.

> ⚠️ **Open item:** confirm which 13 languages Varnamala supports (Phase 0 reads this from the repo). If Urdu is one of them, its roman form must be authored from the spoken form and reviewed by a speaker; it can't be derived from the script.

## 4. Validation (CI must enforce)

1. Both files are schema-valid.
2. The telling covers every scene beat, with no extras.
3. Every `cue` used in a telling exists in `scene.cues`.
4. `chunks` cover every token index exactly once, in order.
5. Every `fn` code is in the shared list.
6. `audio` is optional (text-to-speech is the default); if given, the file must exist.
7. Timings, where present, are monotonic and inside the audio duration.
8. Every asset referenced by the scene appears in `ASSETS_LICENSES.md` with a CC0, CC-BY or OFL licence.
9. `beta` tellings show the beta label and the "Report a mistake" link.
10. **Coverage report:** for each telling, the % of tokens that are `loan`/`name` plus the lemma count, to help authors hit the target level.

## 5. Authoring workflow (per episode, no human steps required)

1. Claude Code writes the beat sheet: 8–15 beats, cliffhanger, memento, steal-this-line.
2. Claude Code builds the scene: panels, cues, gist cards, and any missing art as SVG code.
3. Claude Code writes the tellings, marked `beta`.
4. Voice: `ruby tool/render_story_audio.rb` records every line and word with ElevenLabs v3 (cached; `--dry-run` shows the cost). Anything unrecorded falls back to device text-to-speech from the `n` field.
5. CI validation, then mute-mode check, then ship.
6. Community fixes arrive as GitHub issues or pull requests; a checked telling moves to `approved`.
