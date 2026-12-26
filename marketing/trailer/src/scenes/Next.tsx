// Where it goes from here.
import React from "react";
import { AbsoluteFill } from "remotion";
import { Stage } from "../components/Layers";
import { Entrance, WordReveal } from "../components/Motion";
import { display } from "../fonts";
import { theme } from "../theme";
import { LEAD, T } from "../timeline";

const length = T.end - T.next + LEAD;

export const Next: React.FC = () => (
  <Stage mode="dark" at={T.next - LEAD}>
    <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", flexDirection: "column" }}>
      <Entrance delay={LEAD + 0.1} exit={length - 0.4}>
        <div
          style={{
            fontFamily: display,
            fontSize: 26,
            fontWeight: 700,
            letterSpacing: "0.22em",
            color: theme.colors.hero,
            marginBottom: 30,
          }}
        >
          COMING NEXT
        </div>
      </Entrance>
      <div style={{ width: 1400 }}>
        <WordReveal
          text="Languages of Native America, Africa and Aotearoa."
          delay={LEAD + 0.3}
          exit={length - 0.4}
          color={theme.colors.paper}
          size={86}
          weight={700}
          align="center"
        />
      </div>
      <Entrance delay={LEAD + 1.4} exit={length - 0.4} style={{ marginTop: 36 }}>
        <div style={{ fontFamily: display, fontSize: 40, fontWeight: 500, color: theme.colors.paperDim }}>
          Built with the people who speak them.
        </div>
      </Entrance>
    </AbsoluteFill>
  </Stage>
);
