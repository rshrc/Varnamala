// The product: one phone that stays on screen through every feature, crossing
// sides between them, with the words on the other side.
import React from "react";
import { AbsoluteFill, interpolate, Sequence, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { Entrance, WordReveal, useRise, useSeconds } from "../components/Motion";
import { PhoneFrame, Screen, phoneWidth } from "../components/Phone";
import { Wipe } from "../components/Wipe";
import { display } from "../fonts";
import { theme } from "../theme";
import { FEATURES, LEAD, T, type Side } from "../timeline";

const H = theme.size.phoneHeight;
const W = phoneWidth(H);
const CENTRE: Record<Side, number> = { right: 1270, left: 650 };
const MOVE = 0.6;
const FADE = 0.22;
// Seconds from the start of this sequence.
const at = (time: number) => time - T.features + LEAD;
const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

const phoneX = (t: number) => {
  let x = CENTRE[FEATURES[0].side];
  for (let i = 1; i < FEATURES.length; i++) {
    const cut = at(FEATURES[i].start);
    const to = CENTRE[FEATURES[i].side];
    if (to === x) continue;
    x = interpolate(t, [cut - MOVE / 2, cut + MOVE / 2], [x, to], { ...clamp, easing: theme.ease.inOut });
  }
  return x;
};

const Words: React.FC<{ index: number }> = ({ index }) => {
  const f = FEATURES[index];
  const length = f.end - f.start;
  const left = f.side === "right";
  return (
    <AbsoluteFill
      style={{
        justifyContent: "center",
        paddingLeft: left ? 230 : 980,
        paddingRight: left ? 980 : 230,
      }}
    >
      <WordReveal
        text={f.title}
        delay={0.2}
        exit={length - 0.32}
        hero={f.hero}
        color={theme.colors.ink}
        size={f.title.length > 30 ? 78 : theme.size.headline}
        weight={700}
      />
      <Entrance delay={0.7} exit={length - 0.36} style={{ marginTop: 30 }}>
        <div
          style={{
            fontFamily: display,
            fontSize: theme.size.sub,
            fontWeight: 500,
            lineHeight: 1.35,
            color: theme.colors.inkDim,
            maxWidth: 640,
          }}
        >
          {f.sub}
        </div>
      </Entrance>
    </AbsoluteFill>
  );
};

/** A shot's screen, faded in over the one before. */
const Shot: React.FC<{ index: number }> = ({ index }) => {
  const t = useSeconds();
  const shift = FEATURES[index].shift;
  const opacity = index === 0 ? 1 : interpolate(t, [0, FADE], [0, 1], { ...clamp, easing: theme.ease.out });
  return (
    <AbsoluteFill style={{ opacity }}>
      <div
        style={{
          position: "absolute",
          inset: 0,
          transform: shift ? `translateY(${-shift * 100}%)` : undefined,
        }}
      >
        <Screen clip={FEATURES[index].clip} from={FEATURES[index].from - (index === 0 ? 0 : FADE)} />
      </div>
    </AbsoluteFill>
  );
};

export const Features: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const t = frame / fps;
  const rise = useRise(LEAD + 0.05, "gentle");
  const float = Math.sin(frame / 34) * 5;
  const x = phoneX(t);
  // A slight lean into each move, as if carried.
  const tilt = (x - phoneX(t - 1 / fps)) * 0.06;
  return (
    <Wipe x="69%" y="50%">
      <Stage mode="light" at={T.features - LEAD}>
        {FEATURES.map((f, i) => (
          <Sequence
            key={f.clip}
            from={Math.round(at(f.start) * fps)}
            durationInFrames={Math.round((f.end - f.start) * fps)}
            layout="none"
          >
            <Words index={i} />
          </Sequence>
        ))}
        <div
          style={{
            position: "absolute",
            left: x - W / 2,
            top: (1080 - H) / 2,
            opacity: rise,
            transform: `translateY(${interpolate(rise, [0, 1], [140, 0]) + float}px) scale(${interpolate(rise, [0, 1], [0.94, 1])}) rotate(${tilt}deg)`,
          }}
        >
          <PhoneFrame height={H}>
            {FEATURES.map((f, i) => {
              const start = at(f.start) - (i === 0 ? LEAD : FADE);
              const end = at(f.end) + (i === FEATURES.length - 1 ? 1 : FADE);
              return (
                <Sequence
                  key={f.clip}
                  from={Math.round(start * fps)}
                  durationInFrames={Math.round((end - start) * fps)}
                  layout="none"
                >
                  <Shot index={i} />
                </Sequence>
              );
            })}
          </PhoneFrame>
        </div>
      </Stage>
    </Wipe>
  );
};
