// What it costs, and what it will never do.
import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { Entrance, useExit } from "../components/Motion";
import { Wipe } from "../components/Wipe";
import { display } from "../fonts";
import { theme } from "../theme";
import { LEAD, T } from "../timeline";

export const VALUES = ["Free.", "No ads.", "Open source."];
export const VALUE_AT = (i: number) => LEAD + 0.25 + i * 0.8;
const length = T.next - T.values + LEAD;

export const Values: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const out = useExit(length - 0.45);
  return (
    <Wipe>
      <Stage mode="dark" at={T.values - LEAD}>
        <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", flexDirection: "column" }}>
          <div style={{ display: "flex", gap: 54, opacity: 1 - out, transform: `translateY(${-out * 30}px)` }}>
            {VALUES.map((word, i) => {
              const p = spring({ frame: frame - VALUE_AT(i) * fps, fps, config: theme.spring.snappy });
              return (
                <div
                  key={word}
                  style={{
                    fontFamily: display,
                    fontSize: 116,
                    fontWeight: 800,
                    letterSpacing: "-0.025em",
                    color: i === VALUES.length - 1 ? theme.colors.hero : theme.colors.paper,
                    opacity: p,
                    transform: `translateY(${interpolate(p, [0, 1], [60, 0])}px) scale(${interpolate(p, [0, 1], [0.9, 1])})`,
                  }}
                >
                  {word}
                </div>
              );
            })}
          </div>
          <Entrance delay={VALUE_AT(VALUES.length) + 0.1} exit={length - 0.45} style={{ marginTop: 40 }}>
            <div style={{ fontFamily: display, fontSize: 40, fontWeight: 500, color: theme.colors.paperDim }}>
              No lesson is ever behind a paywall.
            </div>
          </Entrance>
        </AbsoluteFill>
      </Stage>
    </Wipe>
  );
};
