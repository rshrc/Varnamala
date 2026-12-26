// Thirteen languages land together, as one beat, in their own scripts.
import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { Entrance, useExit } from "../components/Motion";
import { display, scripts } from "../fonts";
import { theme } from "../theme";
import { LANGUAGES, T } from "../timeline";

const ROWS = [5, 4, 4];
const length = T.features - T.langs + 0.2;

export const Languages: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const out = useExit(length - 0.5, 0.3);
  let index = 0;
  return (
    <Stage mode="light" at={T.langs}>
      <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", flexDirection: "column", gap: 56 }}>
        <div style={{ opacity: 1 - out, transform: `translateY(${-out * 30}px)` }}>
          {ROWS.map((count, row) => {
            const items = LANGUAGES.slice(index, index + count);
            index += count;
            return (
              <div key={row} style={{ display: "flex", justifyContent: "center", gap: 28, marginBottom: 34 }}>
                {items.map((language, i) => {
                  // From the middle outwards, two frames apart: one beat, not a roll call.
                  const order = Math.abs(i - (count - 1) / 2) + row * 0.5;
                  const p = spring({ frame: frame - 2 - order * 2, fps, config: theme.spring.snappy });
                  const float = Math.sin((frame + row * 20 + i * 13) / 28) * 3;
                  return (
                    <div
                      key={language.english}
                      style={{
                        display: "flex",
                        flexDirection: "column",
                        alignItems: "center",
                        width: 262,
                        opacity: p,
                        transform: `translateY(${interpolate(p, [0, 1], [50, 0]) + float}px) scale(${interpolate(p, [0, 1], [0.86, 1])})`,
                      }}
                    >
                      <div
                        style={{
                          fontFamily: scripts[language.script],
                          fontSize: language.script === "urdu" ? 58 : 66,
                          fontWeight: 600,
                          color: theme.colors.ink,
                          lineHeight: language.script === "urdu" ? 1.9 : 1.5,
                          height: 104,
                          display: "flex",
                          alignItems: "center",
                        }}
                      >
                        {language.native}
                      </div>
                      <div
                        style={{
                          fontFamily: display,
                          fontSize: 22,
                          fontWeight: 500,
                          letterSpacing: "0.02em",
                          color: theme.colors.inkDim,
                        }}
                      >
                        {language.english}
                      </div>
                    </div>
                  );
                })}
              </div>
            );
          })}
        </div>
        <Entrance delay={0.55} exit={length - 0.5}>
          <div style={{ fontFamily: display, fontSize: 44, fontWeight: 600, letterSpacing: "-0.02em", color: theme.colors.ink }}>
            13 languages to start. <span style={{ color: theme.colors.hero }}>More on the way.</span>
          </div>
        </Entrance>
      </AbsoluteFill>
    </Stage>
  );
};
