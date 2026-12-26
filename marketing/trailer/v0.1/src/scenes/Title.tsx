// The name, and what it stands for.
import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { WordReveal, useExit } from "../components/Motion";
import { Wipe } from "../components/Wipe";
import { display } from "../fonts";
import { theme } from "../theme";
import { LEAD, T } from "../timeline";

const NAME = "Varnamala";
const length = T.jab - T.title + LEAD;

export const Title: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const out = useExit(length - 0.5);
  const breathe = 1 + Math.sin(frame / 26) * 0.006;
  return (
    <Wipe>
      <Stage mode="light" at={T.title - LEAD}>
        <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", flexDirection: "column", gap: 34 }}>
          <div
            style={{
              display: "flex",
              fontFamily: display,
              fontSize: 210,
              fontWeight: 800,
              letterSpacing: "-0.02em",
              color: theme.colors.ink,
              opacity: 1 - out,
              transform: `scale(${breathe}) translateY(${-out * 30}px)`,
            }}
          >
            {NAME.split("").map((letter, i) => {
              const p = spring({ frame: frame - (LEAD + 0.1) * fps - i * 2, fps, config: theme.spring.smooth });
              return (
                <span
                  key={i}
                  style={{
                    display: "inline-block",
                    opacity: p,
                    transform: `translateY(${interpolate(p, [0, 1], [70, 0])}px)`,
                    filter: `blur(${interpolate(p, [0, 1], [10, 0])}px)`,
                  }}
                >
                  {letter}
                </span>
              );
            })}
          </div>
          <WordReveal
            text="Learning shouldn't feel like punishment."
            delay={LEAD + 1.3}
            exit={length - 0.5}
            hero="punishment."
            color={theme.colors.inkDim}
            size={54}
            weight={600}
            align="center"
          />
        </AbsoluteFill>
      </Stage>
    </Wipe>
  );
};
