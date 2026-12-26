// A circle that opens a scene over the one before it.
import React from "react";
import { AbsoluteFill, interpolate } from "remotion";
import { theme } from "../theme";
import { useSeconds } from "./Motion";
import { WIPE } from "../timeline";

export const Wipe: React.FC<{ x?: string; y?: string; children: React.ReactNode }> = ({
  x = "50%",
  y = "50%",
  children,
}) => {
  const t = useSeconds();
  const r = interpolate(t, [0, WIPE], [0, 150], {
    easing: theme.ease.inOut,
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });
  return (
    <AbsoluteFill style={{ clipPath: r >= 150 ? undefined : `circle(${r}% at ${x} ${y})` }}>
      {children}
    </AbsoluteFill>
  );
};
