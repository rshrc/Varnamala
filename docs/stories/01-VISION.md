# Katha — Story Reading for Varnamala

> *Katha* (कथा / ಕಥೆ / কথা / கதை / కథ…): "story". Almost every Indian language has a version of this word, so the name works across all 13 of Varnamala's languages.

## 1. The one-line idea

**A serialized, illustrated, animated story you *want* to keep reading. It's in romanized target language, pitched at about 80% comprehension, and the illustration acts as the dictionary. You build each episode once and it ships in all 13 languages.**

What brings people back is the story. Notifications, streaks, XP and hearts don't. The question we want learners asking is *"what happens to Dev next?"*, not *"will I lose my streak?"*

## 2. Fit with Varnamala's philosophy

Varnamala already says "no hearts, no energy." Katha keeps that promise:

| We do | We don't |
|---|---|
| Cliffhangers, recurring characters, humour | Streaks, XP, leaderboards, guilt notifications |
| Mementos inside the story world (bus ticket, rent receipt) | Points, badges and "+10" popups |
| Unlocks that reward re-reading (bonus scenes) | Paywalls and energy timers |
| Quiet progress ("You understood ~86% of this") | Red error states and lost lives |

## 3. The core architecture idea: **one story, thirteen tellings**

Making art and animation 13 times would kill the project. So we split every episode into two layers:

| Layer | Made | Contains |
|---|---|---|
| **Scene layer** (language-neutral) | **Once** per episode | Panels, characters, animations, camera moves, ambient sound, *beats* (story moments with IDs) |
| **Telling layer** (per language) | **Once per language** | Text for each beat, tokens (lemma, gloss, morphemes, chunking), voice audio, word timings, the cue links that tie tokens to scene actions |

A beat like `ep01.b07 — Dev haggles, Raju says the meter is broken` is drawn and animated once. The Hindi, Kannada, Tamil, Bengali… tellings each write that beat in their own language and link their own words to the same scene cues (`raju.shrug`, `meter.tap`).

**Adding language #14 means writing text and recording audio. No new art is needed.**

### The setting: a shared city, localized on top

- **Core series:** *Dev in the City*. The city is **Nagara**, a fictional Indian metro made from things every Indian city shares: autos, a chai stall, a PG landlady, a boss, monsoon flooding, a festival.
- **Localization swaps (cheap, data-driven):**
  - Signboard text is rendered from the telling, not baked into the art.
  - Food props come from a swap list: a darshini dosa, a Kolkata cabin roll, a vada pav…
  - Character names can be localized.
  - The festival can be swapped (Ugadi / Gudi Padwa / Poila Boishakh / Puthandu / Bihu / Vishu…), with each variant drawn once and reused.
- **Regional specials (later, optional):** a few language-specific episodes with bespoke art for flavour (a Kolkata Durga Puja special, a Chennai Margazhi special). They're nice to have, but not the backbone.

Dev is **a newcomer who's learning the local language himself**. His confusion is the learner's confusion. That works in every language: in the Tamil telling he's new to a Tamil-speaking city, in the Marathi telling to a Marathi-speaking one. The scene layer doesn't care which.

## 4. The reading loop (StoryLearning's 6 steps, turned into product)

| # | Pass | StoryLearning step | What the learner sees | Rules |
|---|---|---|---|---|
| 1 | **Preview** | Context clues | 5–8 s silent animated establishing shot plus the episode title | No text yet. The brain builds the picture first |
| 2 | **Flow read** | Read all the way through | Text with audio and the *spotlight* (§5). The illustration reacts to each sentence | **No glosses.** Tapping a word only replays its audio |
| 3 | **Gist check** | Pause and summarise | 3–4 *picture cards* to order, or "which picture is what happened?" | No text quiz and no buzzer. A miss just shows the right order. **Language-neutral, built once** |
| 4 | **Lens read** | Read it again | Same text, now with tools: tap-to-gloss, the grammar lens, slow audio | This is where the grammar becomes visible |
| 5 | **Cliffhanger & tease** | Keep going | Last panel freezes on the hook, plus a "Next episode" card | One line to "steal" for real life |

**Level gate:** each episode shows *"You'll know ~84% of this"*, computed from the learner's known words in that language (§7). Recommend episodes in the **80–95%** band.

## 5. Fixation and highlights: the visual reading system

There are five layers, each toggleable, with defaults tuned per pass. **All of them are language-agnostic in code.** The differences between languages live in data.

### 5.1 Spotlight (eye fixation)
- The current sentence is at full ink. Past sentences fade to about 45% and upcoming ones to about 25%.
- The current *phrase chunk* (2–4 words, authored per telling) gets a soft paper-highlight band behind it.
- *Why:* new readers fixate on every word. Chunking trains phrase-level reading. (I'm not proposing "bionic reading" bolded first letters: the evidence is weak and it looks noisy.)

### 5.2 Karaoke word sync
- The current word gets an underline that slides between words while audio plays (120 ms ease, never a hard jump).
- Timings come from a tap-along authoring tool (Phase 3) or forced alignment.

### 5.3 Living illustration (the big idea)
- **Words that name something on screen are linked to it.** When the sentence says the word for "tea", Dev lifts the glass at that moment. In Hindi that's *chai*, in Kannada *chaha*, in Tamil *teneer*, and in Bengali *cha*. **One animation serves all 13 languages.**
- Linked words get a thin underline in the object's colour, and the object glows for a moment when the word is spoken.
- The learner understands the word because they **saw** it, without any translation.

### 5.4 Grammar lens (Lens pass only)
The lens is one feature; each language supplies its own rules as data:
- **Dravidian languages (Kannada, Tamil, Telugu, Malayalam)** are agglutinative, so the lens splits the word: `Bengaluru·ge`, `veeTT·ukku`, `inTi·ki` (all "to (the) X").
- **Indo-Aryan languages (Hindi, Marathi, Bengali, Gujarati, Punjabi, Odia, Assamese…)** use postpositions and inflections, so the lens colours the particle or ending: `ghar **ko**`, `ghar**aat**` (Marathi), `bari**te**` (Bengali).
- Every language uses the **same colour per grammatical function**: direction (to), location (in/at), possession (of), plural, past… So a learner moving from Kannada to Telugu already *sees* where "to" is.
- A tap on a marker shows a tiny card: **"to / for"**, with 3 examples taken *from episodes they've already read in this language*.

### 5.5 Scaffold fade
- 1st–2nd exposure of a word: object link or dotted underline (glossable in Lens).
- 3rd–5th: lighter support.
- After that: plain text. You know it now.
- Driven by per-user, per-language word-exposure counts.

### 5.6 English letters only
- The learner **never sees Indian script**. Everything on screen is in English letters.
- The native-script text stays in the data files, hidden. Reviewers and voice recorders read from it, and it lets us regenerate spellings if the scheme changes.

## 6. One romanization scheme for all languages

This is a real advantage: **learn the reading scheme once and it transfers to every language.**

- **One shared, ASCII-friendly learner scheme** across all Indic scripts, derived from ISO 15919 and simplified:
  - Long vowels doubled: `aa ii uu ee oo`.
  - Retroflex consonants in capitals: `T D N L` (vs dental `t d n l`).
  - Aspirates with `h`: `kh gh ch jh th dh ph bh`.
  - `sh` / `Sh`.
  - Nasalisation `~` (e.g. `maa~`).
- **Two display modes** (same data, a different renderer):
  - *Casual*: no capitals, reads like WhatsApp.
  - *Precise*: capitals shown, for people who care about retroflexes.
- **Spell how it sounds, not how it's written.** Each language gets a `pronunciation_rules` file:
  - Hindi schwa deletion: *kamal*, not *kamala*.
  - The Bengali inherent vowel is *o*.
  - Marathi and Kannada colloquial contractions.
  - Spoken register over literary register (*hogtini* vs *hoguttEne* in Kannada).
- **Pipeline:** native script → transliteration library → per-language pronunciation rules → **human review**. The native script stays stored as the source of truth, so reviewers can check it and any later scheme change is a re-run, not a rewrite.
- ⚠️ **Urdu, if it's one of the 13:** Perso-Arabic script doesn't write most short vowels, so romanization must come from the spoken form and be reviewed by a speaker.

## 7. Leveling (the 8-out-of-10 rule)

- Every token in each telling carries its `lemma`, so no NLP pipeline is needed for any language.
- `coverage = known_lemmas / total_tokens` per telling. Proper nouns and English loanwords count as known, which helps beginners a lot: *bus, office, boss, meter, advance*.
- "Known" comes from Varnamala's existing per-language learned-vocab store (Phase 0 finds where that lives).
- Flow-read completion bumps exposure counts, so reading itself teaches vocabulary.
- **Same story, different difficulty:** a telling can be written at A1 or A2 level for the same beats. Later, the shelf picks the version that lands closest to 85%.

## 8. Hooks without notifications

1. **Serialized cliffhangers.** Episode 1 ends with the landlady demanding *ten months' deposit* and Dev's bag hitting the floor.
2. **A cast people care about:** the landlady (terrifying, secretly kind), the auto driver (philosopher), the boss (motivational WhatsApp forwards), Priya (a colleague who becomes Dev's friend and translator), and the chai-stall guy who remembers everyone's order.
3. **Adult humour that's pan-Indian:** rent deposits, auto meters that "don't work", the plumber who'll come "tomorrow" forever, the PG Wi-Fi password saga.
4. **Dev's room (memory palace).** Each episode leaves a memento in Dev's room. Tapping it replays the line from that moment, *in whichever language you're reading*.
5. **Re-read rewards.** Finishing the Lens pass unlocks a 3-panel *"What if…"* bonus scene.
6. **"Steal this line."** One phrase the learner can use tomorrow.
7. **Previously on…**, a 3-panel recap in the target language, which is free spaced repetition.
8. **Shareable panel:** export a panel with its line as an image card.
9. **The polyglot unlock (unique to us):** someone who has finished an episode in Hindi can read the *same episode* in Marathi or Bengali. They already know the plot, so the gist comes free and comprehension feels higher. That's a natural pull into a second language, and nobody else can offer it.

## 9. The mute test (a hard rule for every scene)

**Someone who knows zero words of the language must be able to say what happened in the scene, with the text hidden and the sound off.**

How we get there:
- **One clear action per beat.** If a beat can't be acted out, rewrite the beat.
- **Big body language**, like silent film: the shrug, the wide eyes, the dropped bag.
- **Props carry meaning.** Raju holds up fingers for the price. The meter shows a cross. The landlady holds up ten fingers.
- **Picture bubbles.** During the silent Preview pass, speech bubbles show small icons, not words: a rupee note with "150", a broken meter, a shocked face. In later passes the words replace the icons.
- **Numbers as digits** on props (the meter, a note) whenever a price matters.

**The test:** you watch the scene in mute mode. If the story isn't obvious, it goes back for rework. Showing it to a few friends who don't know the language is a bonus, not a requirement.

## 9b. Season 1: *Dev in the City* (language-neutral beats)

| Ep | Title | Life situation | Cliffhanger |
|---|---|---|---|
| 1 | Arrival | Bus stand chaos, haggles with an auto | "Ten months' advance" |
| 2 | Advance | Rent negotiation with the landlady | She asks if he eats meat… |
| 3 | First Morning | First night, a mosquito, tanker water, a chilli breakfast | "Your boss already paid" — who? |
| 4 | First Day | Office, meets the boss and Priya, lunch from her tiffin | A weekend deadline |
| 5 | Weekend | The boss's 5 a.m. message, street cricket, roasted corn | Rain. The road is a river |
| 6 | Monsoon | Raju's free ride and his past, dinner in a power cut | "My son's coming. His room is your room." |
| 7 | Out of Gas | Moved to the terrace; the son only speaks "bro"; the gas runs out, the booking line says seven days; Chai Anna's spare cylinder rides home in Raju's auto | The boss walks in for dinner: "Akka!" |
| 8 | The Fight | The boss is the landlady's little brother, "Kittu". He takes the credit for the demo Dev fixed live; Dev argues back, and the word for "enough" at dinner becomes the word for "enough" at work | "Pack your bag." |
| 9 | Festival | Deepavali. Dev packs, thinking he's fired; the son admits his "bro" is how a newcomer copes; everyone gathers at the door. It's a promotion, to Dev's home town | Priya: "Are you going?" Boom. |
| 10 | My City | A ward meeting about the drains with a neta who only smiles. Dev's speech, in "a little, a little": "This is my city now." He stays, and ends up on the neta's poster | Amma: "Then I'm coming there. With pickles." |

Difficulty climbs across the season: Ep 1 is about 120 tokens in present tense, and Ep 10 about 400 tokens with past tense and reported speech.

## 9c. Season 2: *The Lake*

Two women who would never otherwise meet, a mother from the other end of the
country and a Bengaluru widow, find each other through a dying lake. Drawn from
real Bengaluru: the volunteers who brought lakes like Jakkur and Kaikondrahalli
back, the foam fires on Bellandur, Rajyotsava on November 1st, the groundnut fair
at Basavanagudi.

The rule for every episode: one gentle laugh, one real moment, and someone who
changes a little. Heart first; satire stays in the background.

**Arcs.** Amma: from fixed ideas about "the South" to understanding why this city
and its language matter to the people in it. The landlady (Sharada in Kannada,
Kamla in Hindi): from thirty years of being "Owner Amma" to telling her story. Dev:
from newcomer to the one who connects people. The son: speaks Kannada in public,
for his mother's lake. Raju: fished in that lake the year he arrived. Kittu: swam
in it as a boy with his sister.

| Ep | Title | What happens | Ends on | Status |
|---|---|---|---|---|
| 1 | Amma | Amma arrives, offers to pay Raju, worries nobody will understand her. Her mango pickle has garlic, which the landlady's house doesn't eat; the landlady quietly lets her keep it on the terrace | At dawn, the landlady lays flowers on a foam-covered lake and talks to her late husband. Amma knows that voice: she talks to Dev's father the same way | Written, voiced |
| 2 | The Lake | The landlady's husband walked by this lake every morning for forty years; when they married you could swim in it. Amma understands half the words and all of the story | The foam on the lake catches fire | Written, voiced |
| 3 | Name | Amma asks the landlady her name. Nobody has, in thirty years. Recipes swapped, words swapped | A notice: part of the lake will be filled in for apartments | Written, voiced |
| 4 | Sunday | Priya's lake volunteers. Dev, Raju and Chinnu clean the shore; the two women cook for everyone. Raju: "When I came, I fished here" | Hardly anyone comes, and the next Sunday is rained out | Written, voiced |
| 5 | Rajyotsava | November 1st. Amma asks, half suspicious, why language matters so much here. The landlady answers with pride, not anger, and Amma hears her own mother tongue in it In the Hindi telling, the neighbourhood music evening. | Kittu, alone at the lake at night | Written, voiced |
| 6 | Kittu | Kittu and his sister swam in that lake as children. The boss is a little brother again; he brings his office to the next Sunday, and means it this time | Amma's train ticket: she leaves in two weeks | Written, voiced |
| 7 | The Water | Raju's daughter, studying environmental engineering, tests the water with Chinnu and follows the sewage to a pipe under 'Lake View Apartments'. Driving her home, Raju: "When I came here, I couldn't read English. Today, you read the water." | The land under Lake View was the landlady's. Her husband sold it, twenty years ago | Written, voiced |
| 8 | Kadlekai Parishe | The groundnut fair (the old temple fair in Hindi): farmers thank the soil first; Kittu buys the three cones he cried for as a boy. On the terrace the landlady tells the truth: the land paid for Kittu's college, and her husband walked by the lake every morning after, "saying sorry to it". Amma: "Then we'll finish what he started. Together." | The son calls: "I'm coming. For Ma." | Written, voiced |
| 9 | The Hearing | In the ward office hall, three minutes each. Raju: the lake fed him. Lakshmi: the numbers, one pipe. The landlady confesses: the land was theirs, the mistake was theirs, let no one else make it. The son arrives with his suitcase and speaks, in rusty Kannada (Hindi in the Hindi telling), for his mother's lake | The filling is stopped; the cleaning is "our job" | Written, voiced |
| 10 | Goodbye | Amma's last Sunday: less foam. Gifts at the door: bisi bele bath powder for mango pickle without garlic. Raju gets his tea "from her hands". At the station each woman says goodbye in the other's language. After an unseasonal rain, the first birds in years land on the lake: "Dear... look. They've come back." | Amma's text: "Next year, Dasara. I'm coming." (Holi in the Hindi telling) | Written, voiced |

New learner ground: past tense as everyday storytelling, reported speech ("Amma says…"),
polite versus intimate forms (Amma and the landlady switch the moment they become
friends), and numbers and bargaining at speed.

**Kids shelf:** Panchatantra and Jataka-style fables (the source stories are ancient and public domain; we write our own retellings). One scene layer, 13 tellings.

## 10. Art direction: "bloody good taste"

Taste comes from **constraint and consistency**.

- **One style everywhere: Kenney** (CC0) for both people and sets, so nothing clashes.
- **Characters:** Kenney character packs with separate limb sprites and vector sources (Toon Characters, Modular Characters). Parts stay separate so they can be animated as paper cutouts.
- **No human artists needed.** Everything Kenney doesn't have is **drawn by Claude Code as SVG written in code**, in the same flat, simple-shape style (the "Nagara kit"):
  - Skin tones, hair, and clothes: saree, lungi, kurta, khaki auto-driver shirt.
  - Set pieces: auto-rickshaw, chai stall, steel tumbler, meter.
  - A shared face set of eyes and mouths (neutral, happy, shock, smug, angry, sad) that fits every character.
- **Self-check loop:** Claude Code renders each drawn piece to PNG next to a Kenney piece, looks at it, and fixes it until the two match in shape language, line weight and colour.
- **Keep shapes simple.** Code-drawn art looks good when it's flat and geometric, and bad when it tries to be detailed. Simple is the style, on purpose.
- **Recolour everything** to our 5-colour palette, with paper grain on top, so it reads as ours and not as a stock game.
- **Fallback:** if Kenney packs can't be downloaded or don't fit, Claude Code draws the characters in code too, in the same flat style.
- **Palette:** 5 colours plus paper, anchored on Varnamala teal.
  - Paper `#F6F1E7` · Ink `#22262A` · Teal `#1F727E` · Marigold `#E8A33D` · Brick `#B5523B` · Leaf `#6E8B4E` (spare)
  - The grammar-lens function colours come from this palette.
- **Texture:** a subtle paper grain at 3–5% opacity. This one detail is most of the storybook feel.
- **Type:**
  - Reading text: **Literata** (OFL). It handles romanized text and diacritics well.
  - Reading size 20–22 px, line-height 1.6, max ~34 characters per line on mobile.
- **Signboards and on-screen text** are rendered from telling data, never baked into PNGs. That keeps the art language-neutral.
- **Motion:**
  - Idle loops: random blinks every 4–7 s, chai steam, a ceiling fan.
  - Sentence-triggered actions last 300–600 ms with ease-out. Nothing bounces and there's no confetti.
  - Moving between panels is a camera pan with 3-layer parallax.
  - `prefers-reduced-motion` is respected.
- **Sound:**
  - **Voice: the phone's built-in text-to-speech**, reading the hidden native-script text. It's free and needs no recording. Human recordings are optional later; if a contributor adds one, it replaces the machine voice for that line.
  - CC0 ambient beds (traffic, a pressure-cooker whistle, monsoon on a tin roof). These are shared across languages.

## 11. Tech: all free, all inside Flutter

**No Godot and no Rive.** Everything runs inside the Varnamala Flutter app.

- **Flame** (free, open source) is the 2D engine for scenes, and later for the walk-around game. *(Superseded: the scenes moved to Rive, and Flame was removed on 2026-12-28.)*
- **Cutout animation in code.** Character parts are moved by small named moves: `nod`, `shrug`, `wave`, `blink`, `laugh`, `shock`, `walk`… About 15 moves, written once, shared by every character.
- **Story files call moves by name** (`raju.shrug`), so writers never touch code.
- **Art needs no tools or artists:** Kenney packs plus SVG drawn in code by Claude Code.
- **Why not Godot:** a second engine, a second language, a multi-MB extra download and a bridge between two apps, for no gain at this art style.
- **Why not Rive:** its editor is a paid, closed product. We want contributors to need nothing but free tools.
- **Later game (*Nagara*):** a Flame screen in the same app, reusing the same characters, moves and story files.

## 12. Free assets: rules

- **CC0 by default:** Kenney (characters, sets, props, UI, icons, SFX), CC0 Freesound. Open Peeps is the fallback for characters.
- CC-BY only if it's logged with its credit. **No CC-BY-SA or NC.** Fonts must be OFL.
- `ASSETS_LICENSES.md` ledger: file → source URL → licence → author → date, enforced by a CI check.
- Story text is original writing only. Retell fables yourself and never copy modern translations.
