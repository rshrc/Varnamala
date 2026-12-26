// The jab, opening the film: what other apps teach, and what we teach.
import React from "react";
import { AbsoluteFill } from "remotion";
import { Stage } from "../components/Layers";
import { WordReveal } from "../components/Motion";
import { theme } from "../theme";
import { T } from "../timeline";

const swap = T.hookSwap - T.hook;

export const Hook: React.FC = () => (
  <Stage mode="dark" at={T.hook}>
    <AbsoluteFill style={{ justifyContent: "center", alignItems: "center", padding: "0 220px" }}>
      <div style={{ position: "absolute", width: 1480 }}>
        <WordReveal
          text={"Some apps teach languages\nfrom TV shows."}
          delay={0.25}
          exit={swap - 0.3}
          color={theme.colors.paperDim}
          size={88}
          weight={600}
          align="center"
        />
      </div>
      <div style={{ position: "absolute", width: 1480 }}>
        <WordReveal
          text={"We teach the ones\npeople actually speak."}
          delay={swap}
          exit={T.langs - T.hook - 0.3}
          hero="speak."
          color={theme.colors.paper}
          size={88}
          weight={700}
          align="center"
        />
      </div>
    </AbsoluteFill>
  </Stage>
);
