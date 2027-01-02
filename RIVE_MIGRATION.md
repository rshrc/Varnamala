# Rive migration

Every story series has moved from the Flame scene engine to the Rive cast that
Dev in the City used first. This file tracked each character from design to
the app, and stays as the checklist for the next series.

## How a series moves

1. **Design.** A design sheet per series in `~/Work/characters/design/`, drawn
   from the scripts, the language files and `series.yaml`.
2. **Rig.** Each person is a look on the shared Hero rig in `scene.rml`: a
   `HeroCharacter` value, an `Ensemble` animation and its own parts in the cast
   Solos. Hand-written RML; existing IDs are kept. ID ranges: Tamil
   0:5000-5299, Malayalam 0:5300-5599, Odia 0:5600-5899, Telugu 0:5900-6299.
3. **Places.** One RML file per series (`scene_chennai.rml` and so on).
4. **Rig QA.** `rive . --verify`, `rive inspect . --summary`, and a
   `rive . --commands` sheet per person: six emotions, five mouths, fourteen
   gestures, two walk frames, chair and floor (`build/review/qa/sheet_<id>.png`).
5. **Flutter.** A part file under `lib/views/story/scene/rive/` draws the
   series' places. The shared staging only runs Dev's own composites when
   `_dev` is true.
6. **Export.** `assets/rive/story_cast.riv` is re-exported. This needs
   `rive login`, and it is metered (50 exports a month), so each export is
   approved first.
7. **Check in the app.** Render every panel of the series
   (`STORY_SNAPSHOTS=<dir> flutter test test/story_panels_render_test.dart`)
   and look at each one: faces clear of props, people in front of or behind
   counters as the scene means, notices and papers where they read.
8. **Flame out.** Done on 2026-12-28. There is no fallback any more: a new
   series is drawn in Rive from its first panel.

## Status

Columns: Design status, Rig status, Expression coverage, Movement coverage, Lip-sync status, Flutter integration, Screenshot verification. "Rig QA" means the `--commands` sheet has been checked by eye; "awaiting export" means the code is written but the series is still gated off.

| Character | Design | Rig | Expressions | Movement | Lip sync | Flutter | Screenshots | Remaining issues |
|---|---|---|---|---|---|---|---|---|
| **Riya in Chennai (Tamil)** | | | | | | | | |
| Riya | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Selvam | done | done | 6 of 6 | walk, chair, floor, drives the auto | checked | on | rig QA and app panels checked | none known |
| Manager | done | done | 6 of 6 | walk, chair, floor | checked | on | rig QA and app panels checked | glasses don't move with `look_over_glasses` |
| Broker | done | done | 6 of 6 | walk, chair, floor | checked | on | rig QA and app panels checked | none known |
| Kavin | done | done | 6 of 6 | walk, chair, floor, kite | checked | on | rig QA and app panels checked | none known |
| Lakshmi | done | done | 6 of 6 | walk with saree sway, chair, floor (kolam) | checked | on | rig QA and app panels checked | none known |
| Karthik | done | done | 6 of 6 | walk, chair, floor | checked | on | rig QA and app panels checked | none known |
| Muniamma | done | done | 6 of 6 | walk with saree sway, floor (selling) | checked | on | rig QA and app panels checked | bangles not drawn (the arms are shared) |
| Arun | done | done | 6 of 6 | walk, chair, floor | checked | on | rig QA and app panels checked | none known |
| **Meera in Kochi (Malayalam)** | | | | | | | | |
| Meera | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Basheer | done | done | 6 of 6 | walk, chair, floor (folded mundu) | shared mouths, checked | on | rig QA and app panels checked | none known |
| Naseema | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Anu | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Kalyani | done | done | 6 of 6 | walk with saree sway, chair, floor, walking stick | shared mouths, checked | on | rig QA and app panels checked | stick stays upright while walking |
| **Sourav in Bhubaneswar (Odia)** | | | | | | | | |
| Sourav | done | done | 6 of 6 | walk, chair, floor, 14 gestures, phone | shared mouths, checked | on | rig QA and app panels checked | none known |
| Sarojini | done | done | 6 of 6 | walk with saree sway, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Bapi | done | done | 6 of 6 | walk, chair, floor (child-sized by zoom) | shared mouths, checked | on | rig QA and app panels checked | adult knees scaled down; shorts sit a little low up close |
| Lipsa | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Hari | done | done | 6 of 6 | walk, chair, floor (lungi), bare arms | shared mouths, checked | on | rig QA and app panels checked | none known |
| Baba | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| **Simran in Hyderabad (Telugu)** | | | | | | | | |
| Simran | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Padma | done | done | 6 of 6 | walk with saree sway, chair, floor | shared mouths, checked | on | rig QA and app panels checked | the bonam is not drawn (no prop in the scripts) |
| Rao | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Chaitu | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Salim | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Sravya | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | ankle bells not drawn; braid shows only past the far shoulder |
| Shyamala | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Harpreet | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Biji | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Ravi | done | done | 6 of 6 | walk, chair, floor, suitcase | shared mouths, checked | on | rig QA and app panels checked | none known |
| **Kabir in Guwahati (Assamese)** | | | | | | | | |
| Kabir | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | none known |
| Bina | done | done | 6 of 6 | walk with mekhela sway, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Deuta | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | gamosa hangs straight in every gesture |
| Montu | done | done | 6 of 6 | walk, chair, floor (lungi) | shared mouths, checked | on | rig QA and app panels checked | none known |
| Juri | done | done | 6 of 6 | walk, chair, floor (twelve, sized by zoom) | shared mouths, checked | on | rig QA and app panels checked | none known |
| **Maya in Kathmandu (Nepali)** | | | | | | | | |
| Maya (`maya`, node "Maya Thapa") | done | done | 6 of 6 | walk, chair, floor, suitcase | shared mouths, checked | on | rig QA and app panels checked | not the mascot: that artboard is `Maya` in scene_maya.rml |
| Hajuraama | done | done | 6 of 6 | walk with fariya sway, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Bibek | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | on | rig QA and app panels checked | no phone in hand unless `hasPhone` |
| Micro dai | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Pema | done | done | 6 of 6 | walk, chair, floor (Maya's keys, own portrait, plait and momo apron) | shared mouths, checked | on | app panels checked | none known |
| **One Word a Day (Urdu)** | | | | | | | | |
| Nikhil | done | done | 6 of 6 | walk, chair, floor, tea glass | shared mouths, checked | on | rig QA and app panels checked | none known |
| Ameer | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | the moustache hides the closed mouth; open shapes show below it |
| Nusrat | done | done | 6 of 6 | walk with saree sway, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Rustom | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| **Arjun en la Ciudad de México (Spanish)** | | | | | | | | |
| Arjun | done | done | 6 of 6 | walk, chair, floor, suitcase | shared mouths, checked | on | rig QA and app panels checked | none known |
| Doña Lupe | done | done | 6 of 6 | walk with skirt, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Memo | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Chayo | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Sofi | done | done | 6 of 6 | walk, chair, floor (nine, sized by zoom) | shared mouths, checked | on | rig QA and app panels checked | none known |
| **Anu in Hamburg (German)** | | | | | | | | |
| Anu (`anumathew`, node "Anu Mathew") | done | done | 6 of 6 | walk, chair, floor, suitcase | shared mouths, checked | on | rig QA and app panels checked | not Meera's sister `anu` in Kochi |
| Herr Petersen | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Jonas | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Frau Albers | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Emre | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| **Rohan a Napoli (Italian)** | | | | | | | | |
| Rohan | done | done | 6 of 6 | walk, chair, floor, suitcase, plate | shared mouths, checked | on | rig QA and app panels checked | none known |
| Maestro Gennaro | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Nonna Titina | done | done | 6 of 6 | walk with skirt, chair (a `NapoliChair` under her in the pizzeria), floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Chiara | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |
| Salvatore | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | on | rig QA and app panels checked | none known |

## Movement cues, audited

Each series' cues compared with what the Rive cast can play.

**Tamil.** Every character move maps to a Hero action. `yawn` was missing from
`storyRiveMoves` and has been added. Poses: `standing*`, `in_auto*`, `on_bed*`,
`in_bed` (wake), `floor_meal`, `selling` and `kolam` (floor), `in_cinema`
(chair), `standing_comics` (read_book), `flying_kite`, `standing_rasam`,
`standing_coffee`. Scene cues: kolam draw/smudge/fix, signal go_green, cow
look/walk_off, power cut, candle, diya, fireworks, rain, fan, clock and crowd
all have something to draw.

Not covered yet:

- The meter's `tap_glow` and `show_broken` only show on Dev's arrival composite.
- The Pongal fireworks use the shared burst, not a Chennai-specific one.

**Malayalam.** Every pose is `standing` (Kalyani has one `standing_phone`). Moves: smile, think, eyes_wide, fume, sigh_nod, point, nod, head_shake, wave; all map. The one scene cue, `door.open`, swings the blue door open. Props: the blue and red bags (at the owner's feet), the door photo, letter, route map and wet route map (held), the notice (on the wall), and the rain coming (clouds).

**Odia.** Every pose is `standing` (Sourav has one `standing_phone`). Moves: eyes_wide, smile, nod, think, sigh_nod, fume, cheer, point, head_shake, wave; all map. No props and no scene cues. All 26 backgrounds have a drawing: 14 of the series' own, the Cuttack house and dining room at night as the shared interior under Twilight, and the terrace, office, kitchen and dining room from the shared staging.

**Telugu.** Every pose is `standing` except Ravi's one `standing_suitcase`, which the shared staging draws. Moves: smile, eyes_wide, point, sigh_nod, think, nod, cheer, wave, head_shake, fume; all map. No props and no scene cues, so the bonam, the jasmine garland, the steel tin and the jammi leaves live only in bubbles. All 26 backgrounds have a drawing: 14 of the series' own, the Bathukamma tower for `punjab_home_festival`, Lohri's fire under Twilight and Sankranti's kites laid over the shared terrace, and the terrace, office, kitchen and dining room from the shared staging. The shared terrace's crane and sweet box are now Dev's alone; every other series' daytime terrace was going to inherit them.

## Rig limits found along the way

- The jawline shapes carry Dev's skin colour hard-coded, so new looks leave
  them off.
- The chappals carry a fixed skin colour (B9713F).
- The landlady's saree (Dev series) still passes through a chair when seated.
  Tamil sarees use the new Lower garments pivot, which squashes them for chair
  and floor.

## Verification log

- 2026-12-27: Tamil rig QA. `rive . --verify` 0 errors, inspect problems [],
  nine `--commands` sheets checked.
- 2026-12-27: Malayalam rig QA. Five `--commands` sheets checked; Kalyani's stick moved off the hand after it crossed her face in gestures; Basheer's shirt shortened so the mundu shows.
- 2026-12-27: Odia rig QA. Six `--commands` sheets checked; Hari's lungi checks narrowed where they stuck out past the cloth. Fourteen places screenshotted; black gaps on the cart street and Cuttack street, the stadium's solid centre circle and the bus floor fixed.
- 2026-12-27: Telugu rig QA. Ten `--commands` sheets checked; Padma's and Ravi's grey streaks redrawn after they read as white bars beside the eyes, Padma's pallu widened out from behind her arm. Fourteen places screenshotted; black bands on the Ludhiana courtyard, the muggu lane and the flower market fixed.
- 2026-12-27: `flutter test test/story_panels_render_test.dart`, all 376 panels
  byte-for-byte identical to the snapshots taken before any change (Tamil is
  still gated, so this proves the shared staging changes left Dev alone).
- 2026-12-28: cast exported twice (974,552 then 974,562 bytes). Every series
  switched on and all 272 non-Dev panels looked at. Fixed: the Kochi notice
  shared the artboard name `Notice` with the lake sign, so Dev's s2e03 sign
  turned into a sheet of paper (renamed `KochiNotice`); the kitchen counter
  and chai-stall counter covered the faces of people standing behind them
  (now drawn behind the cast unless someone is `cooking` or the `chaiwala` is
  there); the cow at Riya's signal was never drawn; the print press roller read
  as a hair bun; pinned Kochi notices sat beside the speaker's head.
- 2026-12-28: Flame deleted: 82 files under `lib/views/story/scene/`, the
  `flame` and `flame_test` packages, the Flame branches of two tests. All 104
  Dev panels byte-for-byte identical to the snapshots taken before any change.
- 2027-01-01: Assamese, Nepali and Urdu cast and places. Thirteen new looks on
  the Hero rig (scene.rml), eight places in `scene_guwahati.rml`,
  `scene_kathmandu.rml` and `scene_mumbai.rml`. Thirteen 29-frame `--commands`
  sheets checked. Fixed before export: Nusrat's pallu sat behind her near arm
  (moved to the far shoulder, like the other sarees), Kabir's and Bina's hair
  partings poked above the hair, Hajuraama's nose stud sat by her mouth, black
  gaps under the Guwahati skies, the microbus floor hidden behind its body
  panel, and One Word a Day's gate scene falling back to Dev's sunny street
  (now its own `juhu_gate_rain`). Mumbai's Irani cafe is `JuhuCafe`, not
  Hyderabad's `IraniCafe`, which looks out on the Charminar. Cast exported twice
  (1,029,260 then 1,031,962 bytes). All 396 earlier panels byte-for-byte
  identical to the snapshots taken before any change; the 15 new panels looked
  at in tests and in the web reader (`STORY_PREVIEW=as,ne,ur`). All fifteen
  scenes recorded and pushed the same day; the series are on the shelf.
- 2027-01-01: Spanish, German and Italian cast and places. Fifteen new looks
  on the Hero rig, twelve places in `scene_mexico.rml`, `scene_hamburg.rml`
  and `scene_napoli.rml`, and a `NapoliChair` the pizzeria puts under whoever
  sits. Fixed before export: Memo's beard sat low enough to read as a bib,
  Jonas's beard was see-through, Salvatore's moustache sat on his mouth,
  Rohan's faded sides read as a beanie, the bakery's coffee machine and cash
  card made a face, the bar's lever machine read as a robot, the Naples sky
  and the pizzeria wall stopped short of the ground, and Nonna Titina sat on
  thin air. Cast exported twice (1,100,504 then 1,101,019 bytes). All 411
  earlier panels byte-for-byte identical to the snapshots taken before any
  change. All fifteen scenes recorded, checked against the scripts and pushed
  the same day; the series are on the shelf.
- 2027-01-02: episodes 2 to 5 for the six new series. Pema (Maya's friend
  from the momo shop) on the Hero rig, and five places: `AzoteaDay` (the
  Coyoacán roof by day, volcano and jacaranda), `HamburgSupermarket` (the
  Pfand machine), `HamburgBuergeramt` (ticket number board), `GuwahatiGhat`
  (the Brahmaputra, Umananda and the ferry) and `KtmAsan` (Asan Chowk's
  market temple). Cast exported once (1,118,162 bytes). Of 546 panels, 535
  are byte-for-byte identical to snapshots taken with the old cast; the 11
  that changed are exactly the panels on those five places or with Pema in
  them, and were looked at.
