# The Varnamala ad

A 45-second YouTube ad, 1920x1080 at 60fps: Maya and the real app, no people.
Everything here rebuilds it; the frames, footage and audio go in `build/`
(not in git). The finished file is copied to `media/varnamala-ad.mp4`.

```bash
cd marketing/ad && npm install && cd ../..             # once
node marketing/ad/capture.js                           # app footage, from the web build on :7357
flutter test marketing/ad/maya_frames_test.dart        # Maya's actions as PNG sequences
source ./sound_key.sh
ELEVENLABS_API_KEY="$SOUND_KEY" ruby marketing/ad/sounds.rb   # music + effects (only what is missing)
ruby marketing/ad/beats.rb                             # where the music's beats and hits fall
node marketing/ad/render.js --stills 9,17.7,30         # look at a few frames
node marketing/ad/render.js                            # every frame -> build/video.mp4
ruby marketing/ad/mix.rb                               # soundtrack -> build/varnamala-ad.mp4
```

- `composition.js` is the whole edit: scene times, words on screen, Maya's
  actions, and the sound cues, all as functions of time. Change the timing
  there and both picture and sound follow.
- The footage is the real app, recorded headless (audio muted) by
  `capture.js`. The recorder notes every tap and every moment audio starts,
  so the ad can draw a fingertip and lay the app's own sounds in sync.
- Maya is drawn by the app's Rive runtime in a Flutter test. Web runtimes
  refuse the scripts her file carries and draw a watermark instead.
- The music is cut to the track as generated: the first hit at 8s, the drop at
  16s, a dead stop at 40s. A new track needs `beats.rb` and new times in `T`.
- Copy follows the outreach rules: "13 languages", never "Indian languages"
  or "mission", and only features the app has.
