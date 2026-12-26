// Music, effects and the app's own sounds, every cue placed from the timeline
// and the recordings' tap logs, so picture and sound move together.
import React from "react";
import { Audio, interpolate, Sequence, staticFile, useVideoConfig } from "remotion";
import { CLIPS } from "./clips";
import { CARD_STRIKE, STRIKE_AT, VERDICT_AT } from "./scenes/Hook";
import { VALUE_AT, VALUES } from "./scenes/Values";
import { FEATURES, LEAD, REFUSED, T, TOTAL } from "./timeline";
import { theme } from "./theme";

type Cue = { at: number; src: string; volume: number; from?: number; length?: number; fadeOut?: number };

const fx = (name: string) => `audio/${name}.mp3`;
const story = FEATURES.find((f) => f.clip === "story")!;

// The story's recorded take, laid where the reader played it, and let go
// gently where the shot ends: the shot is timed to end between two lines.
const storyCues = (): Cue[] => {
  const plays = CLIPS.story.plays;
  return plays.flatMap((p, i) => {
    const at = story.start + (p.t - story.from);
    // A line that cannot finish before the cut is not started at all.
    if (at < story.start || at > story.end - 0.6) return [];
    const next = plays[i + 1];
    const natural = (next ? next.from : p.from + 4) - p.from;
    const room = story.end + 0.15 - at;
    return [{ at, src: fx("story_take"), volume: 1.0, from: p.from, length: Math.min(natural, room), fadeOut: natural > room ? 0.25 : 0.06 }];
  });
};

// A click on each tap, and the app's verdict where an answer is checked.
const tapCues = (): Cue[] =>
  FEATURES.flatMap((f) =>
    CLIPS[f.clip].taps.flatMap((tap) => {
      const at = f.start + (tap.t - f.from);
      if (at < f.start - 0.05 || at > f.end) return [];
      const cues: Cue[] = [{ at, src: fx("click"), volume: f.clip === "match" ? 0.22 : 0.32 }];
      if (tap.label === "Check answer") {
        cues.push({ at: at + 0.06, src: fx(f.clip === "mistake" ? "error" : "correct"), volume: 0.42 });
      }
      return cues;
    }),
  );

// Match Madness: the app's chime on each pair made (every second tap).
const matchCues = (): Cue[] => {
  const f = FEATURES.find((x) => x.clip === "match")!;
  return CLIPS.match.taps.slice(1).filter((_, i) => i % 2 === 1).flatMap((tap) => {
    const at = f.start + (tap.t - f.from);
    return at < f.start || at > f.end ? [] : [{ at: at + 0.04, src: fx("correct"), volume: 0.26 }];
  });
};

const mayaCues = (): Cue[] =>
  FEATURES.filter((f) => f.maya?.sound).map((f) => ({ at: f.maya!.at, src: fx(f.maya!.sound!), volume: 0.4 }));

export const CUES: Cue[] = [
  // The hook: the clock ticking, then struck, struck, struck.
  { at: 0, src: fx("tick"), volume: 0.35, length: CARD_STRIKE + 0.1, fadeOut: 0.1 },
  { at: CARD_STRIKE - 0.03, src: fx("strike"), volume: 0.6 },
  { at: CARD_STRIKE + 0.02, src: fx("error"), volume: 0.3 },
  ...REFUSED.map((_, i) => ({ at: STRIKE_AT(i) - 0.03, src: fx("strike"), volume: 0.55 })),
  { at: VERDICT_AT - 0.02, src: fx("hit"), volume: 0.45 },
  { at: T.title - LEAD, src: fx("whoosh"), volume: 0.3 },
  { at: T.title, src: fx("hit"), volume: 0.6 },
  { at: T.title + 0.05, src: fx("maya_call"), volume: 0.5 },
  { at: T.langs - 0.05, src: fx("whoosh"), volume: 0.2 },
  { at: T.features - LEAD, src: fx("whoosh"), volume: 0.3 },
  ...FEATURES.slice(1).map((f) => ({ at: f.start - 0.1, src: fx("click"), volume: 0.2 })),
  ...tapCues(),
  ...matchCues(),
  ...mayaCues(),
  ...storyCues(),
  { at: T.values - LEAD, src: fx("whoosh"), volume: 0.3 },
  ...VALUES.map((_, i) => ({ at: T.values - LEAD + VALUE_AT(i) - 0.03, src: fx("hit"), volume: 0.32 })),
  { at: T.end - LEAD, src: fx("whoosh"), volume: 0.3 },
  { at: T.end, src: fx("hit"), volume: 0.55 },
  { at: T.end + 0.25, src: fx("maya_call"), volume: 0.35 },
  { at: T.end + 0.95, src: fx("shimmer"), volume: 0.32 },
];

// The music steps back while the story's characters speak.
const DUCK: [number, number] = [story.start + 0.6, story.end + 0.1];

const CueAudio: React.FC<{ cue: Cue }> = ({ cue }) => {
  const { fps } = useVideoConfig();
  const frames = cue.length === undefined ? undefined : Math.max(1, Math.round(cue.length * fps));
  const volume = (f: number) => {
    if (frames === undefined || !cue.fadeOut) return cue.volume;
    const fade = cue.fadeOut * fps;
    return cue.volume * interpolate(f, [frames - fade, frames], [1, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  };
  return (
    <Audio
      src={staticFile(cue.src)}
      volume={volume}
      trimBefore={cue.from === undefined ? undefined : Math.round(cue.from * fps)}
      durationInFrames={frames}
    />
  );
};

export const Soundtrack: React.FC = () => {
  const { fps } = useVideoConfig();
  const music = (frame: number) => {
    const t = frame / fps;
    const fadeIn = interpolate(t, [0, 0.4], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: theme.ease.out });
    const duck = interpolate(t, [DUCK[0] - 0.4, DUCK[0], DUCK[1], DUCK[1] + 0.6], [1, 0.28, 0.28, 1], {
      extrapolateLeft: "clamp",
      extrapolateRight: "clamp",
      easing: theme.ease.inOut,
    });
    return 0.8 * fadeIn * duck;
  };
  return (
    <>
      <Audio src={staticFile(fx("music"))} volume={music} />
      {CUES.filter((c) => c.at >= 0 && c.at < TOTAL).map((cue, i) => (
        <Sequence key={i} from={Math.round(cue.at * fps)} layout="none">
          <CueAudio cue={cue} />
        </Sequence>
      ))}
    </>
  );
};
