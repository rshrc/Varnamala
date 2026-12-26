// Maya, the name, the address, and the honest label.
import React from "react";
import { AbsoluteFill, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { Entrance, useSeconds } from "../components/Motion";
import { Maya } from "../components/Maya";
import { Wipe } from "../components/Wipe";
import { display } from "../fonts";
import { theme } from "../theme";
import { LEAD, T } from "../timeline";

export const End: React.FC = () => {
  const { fps } = useVideoConfig();
  const t = useSeconds();
  const float = Math.sin(t * 1.6) * 4;
  return (
    <Wipe>
      <Stage mode="light" at={T.end - LEAD}>
        <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", flexDirection: "column" }}>
          <div style={{ display: "flex", alignItems: "center", gap: 18 }}>
            <Entrance delay={LEAD + 0.05} rise={50}>
              <div style={{ transform: `translateY(${float}px)` }}>
                <Maya size={250} delay={Math.round((LEAD + 0.05) * fps)} />
              </div>
            </Entrance>
            <Entrance delay={LEAD + 0.2} rise={50}>
              <div
                style={{
                  fontFamily: display,
                  fontSize: 168,
                  fontWeight: 800,
                  letterSpacing: "-0.02em",
                  color: theme.colors.ink,
                }}
              >
                Varnamala
              </div>
            </Entrance>
          </div>
          <Entrance delay={LEAD + 0.75} style={{ marginTop: 6 }}>
            <div style={{ fontFamily: display, fontSize: 58, fontWeight: 700, letterSpacing: "-0.02em", color: theme.colors.hero }}>
              varnamala.org
            </div>
          </Entrance>
          <Entrance delay={LEAD + 1.15} style={{ marginTop: 34 }}>
            <div style={{ display: "flex", alignItems: "center", gap: 22 }}>
              <div
                style={{
                  fontFamily: display,
                  fontSize: 26,
                  fontWeight: 700,
                  letterSpacing: "0.08em",
                  color: theme.colors.ink,
                  border: `2px solid ${theme.colors.ink}`,
                  borderRadius: 999,
                  padding: "8px 22px",
                }}
              >
                VERY EARLY BETA
              </div>
              <div style={{ fontFamily: display, fontSize: 32, fontWeight: 500, color: theme.colors.inkDim }}>
                Try a lesson. No sign-up.
              </div>
            </div>
          </Entrance>
        </AbsoluteFill>
      </Stage>
    </Wipe>
  );
};
