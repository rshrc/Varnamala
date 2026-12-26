# The Varnamala launch trailer

A 76-second film, 1920x1080 at 30fps, made with Remotion: the argument on
dark, the product on light, the real app on a phone. No people. The finished
file goes to `media/varnamala-trailer-<version>.mp4`; v0.1 (the phone sliding
side to side, no hook) is kept, with its source in `v0.1/src/`.

```bash
cd marketing/trailer && npm install && cd ../..          # once
node marketing/ad/capture.js words mistake lesson typed match script story league cards   # footage (see marketing/ad)
ruby marketing/trailer/prepare.rb                        # footage -> 30fps clips, Maya frames, app sounds
source ./sound_key.sh
SOUNDS=marketing/trailer/sounds.yaml ELEVENLABS_API_KEY="$SOUND_KEY" ruby marketing/ad/sounds.rb
cd marketing/trailer
npx remotion studio src/index.ts                         # scrub it in a browser
npx remotion still src/index.ts Trailer out/f.png --frame 700 --overwrite
npx remotion render src/index.ts Trailer out/trailer-raw.mp4 --codec h264 --crf 16
ruby master.rb v0.2                                      # two-pass loudness to -14 LUFS -> media/
```

- `src/timeline.ts` is the edit: every scene's time, each feature's shot and
  words. The cuts sit on the music's measured hits; a new track needs
  `ruby marketing/ad/beats.rb public/audio/music.mp3` and new times in `T`.
- `src/theme.ts` holds every colour, easing and spring. One hero colour (the
  app's blue) per frame; strike red only for what the trailer refuses.
- The philosophy is the spine: other apps' locks (hearts, waits, ads) struck
  out, then "Mistakes never lock you out", then free, no ads, open source.
  Competitors are never named.
- Copy rules: "13 languages", never "Indian languages" or "mission"; only
  features the app has; the end card says it is in very early beta.
- `public/` is generated (footage, Maya, audio) and not in git.
- The phone stays in one place: shots change by crossfade and a small push,
  never a slide (v0.1 slid it between sides, and it read badly). Maya reacts
  beside it, with the actions drawn by the app's Rive file (`MAYA_FRAMES`).
- The story shot is timed to end between two lines of the take, and a line
  that cannot finish before the cut is never started.
