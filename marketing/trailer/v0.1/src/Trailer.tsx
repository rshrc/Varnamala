// The whole film: scenes on the timeline, overlapping by a wipe, and the sound.
import React from "react";
import { AbsoluteFill, Sequence, useVideoConfig } from "remotion";
import { End } from "./scenes/End";
import { Features } from "./scenes/Features";
import { Hook } from "./scenes/Hook";
import { Jab } from "./scenes/Jab";
import { Languages } from "./scenes/Languages";
import { Next } from "./scenes/Next";
import { Title } from "./scenes/Title";
import { Values } from "./scenes/Values";
import { Soundtrack } from "./Soundtrack";
import { LEAD, T, TOTAL, WIPE } from "./timeline";

// [scene, starts, ends], in seconds. A scene opened by a wipe starts LEAD
// early, and the one under it stays until the wipe has covered it.
const SCENES: [React.FC, number, number][] = [
  [Hook, T.hook, T.langs + 0.05],
  [Languages, T.langs, T.title - LEAD + WIPE],
  [Title, T.title - LEAD, T.jab - LEAD + WIPE],
  [Jab, T.jab - LEAD, T.features - LEAD + WIPE],
  [Features, T.features - LEAD, T.values - LEAD + WIPE],
  [Values, T.values - LEAD, T.next],
  [Next, T.next - LEAD, T.end - LEAD + WIPE],
  [End, T.end - LEAD, TOTAL],
];

export const Trailer: React.FC = () => {
  const { fps } = useVideoConfig();
  return (
    <AbsoluteFill style={{ background: "#000" }}>
      {SCENES.map(([Scene, start, end], i) => (
        <Sequence key={i} from={Math.round(start * fps)} durationInFrames={Math.round((end - start) * fps)}>
          <Scene />
        </Sequence>
      ))}
      <Soundtrack />
    </AbsoluteFill>
  );
};
