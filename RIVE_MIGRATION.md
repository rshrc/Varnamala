# Rive migration

Every story series is moving from the Flame scene engine to the Rive cast that
Dev in the City already uses. This file tracks each character from design to
the app.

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
7. **Switch on.** The series joins `StoryRiveCast.riveSeries` only after its
   panels have been checked in that export. Until then it keeps the Flame
   scene.
8. **Flame out.** The Flame engine is deleted once all four series are on Rive.

## Status

Columns: Design status, Rig status, Expression coverage, Movement coverage, Lip-sync status, Flutter integration, Screenshot verification. "Rig QA" means the `--commands` sheet has been checked by eye; "awaiting export" means the code is written but the series is still gated off.

| Character | Design | Rig | Expressions | Movement | Lip sync | Flutter | Screenshots | Remaining issues |
|---|---|---|---|---|---|---|---|---|
| **Riya in Chennai (Tamil)** | | | | | | | | |
| Riya | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | none known |
| Selvam | done | done | 6 of 6 | walk, chair, floor, drives the auto | checked | awaiting export | rig QA done | turned-driver render not yet checked in the app |
| Manager | done | done | 6 of 6 | walk, chair, floor | checked | awaiting export | rig QA done | glasses don't move with `look_over_glasses` |
| Broker | done | done | 6 of 6 | walk, chair, floor | checked | awaiting export | rig QA done | none known |
| Kavin | done | done | 6 of 6 | walk, chair, floor, kite | checked | awaiting export | rig QA done | none known |
| Lakshmi | done | done | 6 of 6 | walk with saree sway, chair, floor (kolam) | checked | awaiting export | rig QA done | none known |
| Karthik | done | done | 6 of 6 | walk, chair, floor | checked | awaiting export | rig QA done | none known |
| Muniamma | done | done | 6 of 6 | walk with saree sway, floor (selling) | checked | awaiting export | rig QA done | bangles not drawn (the arms are shared) |
| Arun | done | done | 6 of 6 | walk, chair, floor | checked | awaiting export | rig QA done | none known |
| **Meera in Kochi (Malayalam)** | | | | | | | | |
| Meera | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | none known |
| Basheer | done | done | 6 of 6 | walk, chair, floor (folded mundu) | shared mouths, checked | awaiting export | rig QA done | none known |
| Naseema | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | none known |
| Anu | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | none known |
| Kalyani | done | done | 6 of 6 | walk with saree sway, chair, floor, walking stick | shared mouths, checked | awaiting export | rig QA done | stick stays upright while walking |
| **Sourav in Bhubaneswar (Odia)** | | | | | | | | |
| Sourav | done | done | 6 of 6 | walk, chair, floor, 14 gestures, phone | shared mouths, checked | awaiting export | rig QA done | none known |
| Sarojini | done | done | 6 of 6 | walk with saree sway, chair, floor | shared mouths, checked | awaiting export | rig QA done | none known |
| Bapi | done | done | 6 of 6 | walk, chair, floor (child-sized by zoom) | shared mouths, checked | awaiting export | rig QA done | adult knees scaled down; shorts sit a little low up close |
| Lipsa | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | none known |
| Hari | done | done | 6 of 6 | walk, chair, floor (lungi), bare arms | shared mouths, checked | awaiting export | rig QA done | none known |
| Baba | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | awaiting export | rig QA done | none known |
| **Simran in Hyderabad (Telugu)** | | | | | | | | |
| Simran | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | none known |
| Padma | done | done | 6 of 6 | walk with saree sway, chair, floor | shared mouths, checked | awaiting export | rig QA done | the bonam is not drawn (no prop in the scripts) |
| Rao | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | awaiting export | rig QA done | none known |
| Chaitu | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | none known |
| Salim | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | awaiting export | rig QA done | none known |
| Sravya | done | done | 6 of 6 | walk, chair, floor, 14 gestures | shared mouths, checked | awaiting export | rig QA done | ankle bells not drawn; braid shows only past the far shoulder |
| Shyamala | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | awaiting export | rig QA done | none known |
| Harpreet | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | awaiting export | rig QA done | none known |
| Biji | done | done | 6 of 6 | walk, chair, floor | shared mouths, checked | awaiting export | rig QA done | none known |
| Ravi | done | done | 6 of 6 | walk, chair, floor, suitcase | shared mouths, checked | awaiting export | rig QA done | none known |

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
