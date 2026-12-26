// What other apps put between you and the next lesson, struck out.
import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { WordReveal, useExit, useSeconds } from "../components/Motion";
import { Wipe } from "../components/Wipe";
import { display } from "../fonts";
import { theme } from "../theme";
import { LEAD, REFUSED, T } from "../timeline";

const length = T.features - T.jab + LEAD;
// Each line appears, then is struck through.
export const LINE_AT = (i: number) => LEAD + 0.35 + i * 1.25;
export const STRIKE_AT = (i: number) => LINE_AT(i) + 0.7;
export const VERDICT_AT = LINE_AT(REFUSED.length) + 0.15;

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

const Refused: React.FC<{ text: string; index: number; exit: number }> = ({ text, index, exit }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const t = useSeconds();
  const p = spring({ frame: frame - LINE_AT(index) * fps, fps, config: theme.spring.smooth });
  const strike = interpolate(t, [STRIKE_AT(index), STRIKE_AT(index) + 0.28], [0, 1], { ...clamp, easing: theme.ease.out });
  const out = useExit(exit);
  return (
    <div
      style={{
        position: "relative",
        alignSelf: "flex-start",
        fontFamily: display,
        fontSize: 78,
        fontWeight: 600,
        letterSpacing: "-0.015em",
        color: strike > 0.5 ? theme.colors.paperDim : theme.colors.paper,
        opacity: p * (1 - out) * (1 - strike * 0.35),
        transform: `translateX(${interpolate(p, [0, 1], [-40, 0]) - out * 40}px)`,
        marginBottom: 26,
      }}
    >
      {text}
      <div
        style={{
          position: "absolute",
          left: -8,
          top: "54%",
          height: 7,
          borderRadius: 4,
          width: `calc(${strike * 100}% + 16px)`,
          background: theme.colors.strike,
          opacity: strike > 0 ? 1 : 0,
        }}
      />
    </div>
  );
};

export const Jab: React.FC = () => {
  const verdictOut = length - 0.45;
  return (
    <Wipe>
      <Stage mode="dark" at={T.jab - LEAD}>
        <AbsoluteFill style={{ justifyContent: "center", alignItems: "center" }}>
          <div style={{ display: "flex", flexDirection: "column", width: 1100 }}>
            {REFUSED.map((text, i) => (
              <Refused key={text} text={text} index={i} exit={VERDICT_AT - 0.35} />
            ))}
          </div>
        </AbsoluteFill>
        <AbsoluteFill style={{ justifyContent: "center", alignItems: "center" }}>
          <WordReveal
            text="Not here."
            delay={VERDICT_AT}
            exit={verdictOut}
            hero="here."
            color={theme.colors.paper}
            size={150}
            weight={800}
            align="center"
          />
        </AbsoluteFill>
      </Stage>
    </Wipe>
  );
};
