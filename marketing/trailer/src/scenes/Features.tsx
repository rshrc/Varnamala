// The product. The phone stands still on the right; its screen changes on
// each cut with a small push, the words change on the left, and Maya reacts
// beside it.
import React from "react";
import { AbsoluteFill, interpolate, Sequence, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { Entrance, WordReveal, useRise, useSeconds } from "../components/Motion";
import { MayaCameo } from "../components/Maya";
import { PhoneFrame, Screen, phoneWidth } from "../components/Phone";
import { Wipe } from "../components/Wipe";
import { display } from "../fonts";
import { theme } from "../theme";
import { FEATURES, LEAD, T } from "../timeline";

const H = theme.size.phoneHeight;
const W = phoneWidth(H);
const X = 1270;
const FADE = 0.2;
// Seconds from the start of this sequence.
const at = (time: number) => time - T.features + LEAD;
const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

const Words: React.FC<{ index: number }> = ({ index }) => {
  const f = FEATURES[index];
  const length = f.end - f.start;
  return (
    <AbsoluteFill style={{ justifyContent: "center", paddingLeft: 210 }}>
      <div style={{ width: 760, marginTop: -60 }}>
        <WordReveal
          text={f.title}
          delay={0.12}
          exit={length - 0.28}
          hero={f.hero}
          color={theme.colors.ink}
          size={f.title.length > 30 ? 80 : theme.size.headline}
          weight={700}
        />
        <Entrance delay={0.45} exit={length - 0.3} style={{ marginTop: 28 }}>
          <div style={{ fontFamily: display, fontSize: theme.size.sub, fontWeight: 500, lineHeight: 1.35, color: theme.colors.inkDim, maxWidth: 640 }}>
            {f.sub}
          </div>
        </Entrance>
      </div>
    </AbsoluteFill>
  );
};

/** A shot's screen, faded in over the one before. */
const Shot: React.FC<{ index: number }> = ({ index }) => {
  const t = useSeconds();
  const f = FEATURES[index];
  const opacity = index === 0 ? 1 : interpolate(t, [0, FADE], [0, 1], { ...clamp, easing: theme.ease.out });
  return (
    <AbsoluteFill style={{ opacity }}>
      <div style={{ position: "absolute", inset: 0, transform: f.shift ? `translateY(${-f.shift * 100}%)` : undefined }}>
        <Screen clip={f.clip} from={f.from - (index === 0 ? 0 : FADE)} />
      </div>
    </AbsoluteFill>
  );
};

// A small push on every cut, and a slow drift in between: the phone is held,
// not slid around.
const push = (t: number) => {
  let scale = 1;
  for (let i = 1; i < FEATURES.length; i++) {
    const cut = at(FEATURES[i].start);
    scale -= 0.018 * interpolate(t, [cut - 0.12, cut + 0.05, cut + 0.45], [0, 1, 0], clamp);
  }
  return scale;
};

export const Features: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const t = frame / fps;
  const rise = useRise(LEAD + 0.05, "gentle");
  const float = Math.sin(frame / 34) * 5;
  const turn = Math.sin(frame / 90) * 3;
  return (
    <Wipe x="66%" y="50%">
      <Stage mode="light" at={T.features - LEAD}>
        {FEATURES.map((f, i) => (
          <Sequence key={f.clip} from={Math.round(at(f.start) * fps)} durationInFrames={Math.round((f.end - f.start) * fps)} layout="none">
            <Words index={i} />
          </Sequence>
        ))}
        <div
          style={{
            position: "absolute",
            left: X - W / 2,
            top: (1080 - H) / 2,
            opacity: rise,
            perspective: 2400,
            transform: `translateY(${interpolate(rise, [0, 1], [140, 0]) + float}px) scale(${interpolate(rise, [0, 1], [0.94, 1]) * push(t)})`,
          }}
        >
          <div style={{ transform: `rotateY(${turn}deg)` }}>
            <PhoneFrame height={H}>
              {FEATURES.map((f, i) => {
                const start = at(f.start) - (i === 0 ? LEAD : FADE);
                const end = at(f.end) + (i === FEATURES.length - 1 ? 1 : FADE);
                return (
                  <Sequence key={f.clip} from={Math.round(start * fps)} durationInFrames={Math.round((end - start) * fps)} layout="none">
                    <Shot index={i} />
                  </Sequence>
                );
              })}
            </PhoneFrame>
          </div>
        </div>
        {/* Maya, at the phone's lower left corner, in front of it. */}
        <div style={{ position: "absolute", left: X - W / 2 - 250, top: 1080 - 380 }}>
          {FEATURES.filter((f) => f.maya).map((f) => (
            <div key={f.clip} style={{ position: "absolute" }}>
              <MayaCameo action={f.maya!.action} at={at(f.maya!.at)} size={330} />
            </div>
          ))}
        </div>
      </Stage>
    </Wipe>
  );
};
