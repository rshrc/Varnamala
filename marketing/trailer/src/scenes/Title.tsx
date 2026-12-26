// Maya calls out, the name lands, and what it stands for.
import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { WordReveal, useExit } from "../components/Motion";
import { Maya } from "../components/Maya";
import { Wipe } from "../components/Wipe";
import { display } from "../fonts";
import { theme } from "../theme";
import { LEAD, T } from "../timeline";

const NAME = "Varnamala";
const length = T.langs - T.title + LEAD;

export const Title: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const out = useExit(length - 0.4);
  const maya = spring({ frame: frame - LEAD * fps, fps, config: theme.spring.snappy });
  return (
    <Wipe>
      <Stage mode="light" at={T.title - LEAD}>
        <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", flexDirection: "column", gap: 26 }}>
          <div
            style={{
              display: "flex",
              alignItems: "center",
              gap: 10,
              opacity: 1 - out,
              transform: `translateY(${-out * 30}px)`,
            }}
          >
            <div
              style={{
                opacity: maya,
                transform: `scale(${interpolate(maya, [0, 1], [0.6, 1])}) translateY(${interpolate(maya, [0, 1], [60, 0])}px)`,
              }}
            >
              <Maya size={290} delay={Math.round(LEAD * fps)} action="super_call" />
            </div>
            <div
              style={{
                display: "flex",
                fontFamily: display,
                fontSize: 190,
                fontWeight: 800,
                letterSpacing: "-0.02em",
                color: theme.colors.ink,
              }}
            >
              {NAME.split("").map((letter, i) => {
                const p = spring({ frame: frame - (LEAD + 0.25) * fps - i * 2, fps, config: theme.spring.smooth });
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
          </div>
          <WordReveal
            text="Learning shouldn't feel like punishment."
            delay={LEAD + 1.0}
            exit={length - 0.4}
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
