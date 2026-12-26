// Music, effects and the app's own sounds, every cue placed from the timeline
// and the recordings' tap logs, so picture and sound move together.
import React from "react";
import { Audio, interpolate, Sequence, staticFile, useVideoConfig } from "remotion";
import { CLIPS } from "./clips";
import { STRIKE_AT } from "./scenes/Jab";
import { VALUE_AT, VALUES } from "./scenes/Values";
import { FEATURES, LEAD, REFUSED, T, TOTAL } from "./timeline";
import { theme } from "./theme";

type Cue = { at: number; src: string; volume: number; from?: number; length?: number };

const fx = (name: string) => `audio/${name}.mp3`;

// The story's recorded take, laid where the reader played it.
const storyCues = (): Cue[] => {
  const shot = FEATURES.find((f) => f.clip === "story")!;
  const plays = CLIPS.story.plays;
  return plays.flatMap((p, i) => {
    const at = shot.start + (p.t - shot.from);
    if (at < shot.start || at >= shot.end) return [];
    const next = plays[i + 1];
    const length = Math.min((next ? next.from : p.from + 4) - p.from, shot.end + 0.4 - at);
    return [{ at, src: fx("story_take"), volume: 1.0, from: p.from, length }];
  });
};

// A click on each tap, and the app's verdict where an answer is checked.
const tapCues = (): Cue[] =>
  FEATURES.flatMap((f) =>
    CLIPS[f.clip].taps.flatMap((tap) => {
      const at = f.start + (tap.t - f.from);
      if (at < f.start - 0.05 || at > f.end) return [];
      const cues: Cue[] = [{ at, src: fx("click"), volume: 0.32 }];
      if (tap.label === "Check answer") {
        cues.push({ at: at + 0.06, src: fx(f.clip === "mistake" ? "error" : "correct"), volume: 0.42 });
      }
      return cues;
    }),
  );

export const CUES: Cue[] = [
  { at: T.langs - 0.02, src: fx("hit"), volume: 0.7 },
  { at: T.title - LEAD, src: fx("whoosh"), volume: 0.3 },
  { at: T.title, src: fx("hit"), volume: 0.5 },
  { at: T.jab - LEAD, src: fx("whoosh"), volume: 0.3 },
  { at: T.jab, src: fx("hit"), volume: 0.45 },
  ...REFUSED.map((_, i) => ({ at: T.jab - LEAD + STRIKE_AT(i) - 0.03, src: fx("strike"), volume: 0.55 })),
  { at: T.features - LEAD, src: fx("whoosh"), volume: 0.3 },
  ...FEATURES.slice(1).map((f) => ({ at: f.start - 0.32, src: fx("whoosh"), volume: 0.18 })),
  ...tapCues(),
  ...storyCues(),
  { at: T.values - LEAD, src: fx("whoosh"), volume: 0.3 },
  ...VALUES.map((_, i) => ({ at: T.values - LEAD + VALUE_AT(i) - 0.03, src: fx("hit"), volume: 0.32 })),
  { at: T.end - LEAD, src: fx("whoosh"), volume: 0.3 },
  { at: T.end, src: fx("hit"), volume: 0.55 },
  { at: T.end + 0.25, src: fx("maya_call"), volume: 0.4 },
  { at: T.end + 0.95, src: fx("shimmer"), volume: 0.32 },
];

// The music steps back while the story's characters speak.
const story = FEATURES.find((f) => f.clip === "story")!;
const DUCK: [number, number] = [story.start + 1.2, story.end - 0.1];

export const Soundtrack: React.FC = () => {
  const { fps } = useVideoConfig();
  const music = (frame: number) => {
    const t = frame / fps;
    const fadeIn = interpolate(t, [0, 0.6], [0, 1], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: theme.ease.out });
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
          <Audio
            src={staticFile(cue.src)}
            volume={cue.volume}
            trimBefore={cue.from === undefined ? undefined : Math.round(cue.from * fps)}
            durationInFrames={cue.length === undefined ? undefined : Math.max(1, Math.round(cue.length * fps))}
          />
        </Sequence>
      ))}
    </>
  );
};
