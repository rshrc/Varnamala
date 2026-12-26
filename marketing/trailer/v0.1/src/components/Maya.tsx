// Maya, from the app's own Rive file, as frames: a wave, then idling.
import React from "react";
import { Img, staticFile, useCurrentFrame } from "remotion";

const WAVE = 72;
const IDLE = 60;

export const Maya: React.FC<{ size: number; delay: number }> = ({ size, delay }) => {
  const frame = useCurrentFrame() - delay;
  if (frame < 0) return <div style={{ width: size, height: size }} />;
  const src =
    frame < WAVE
      ? `maya/wave/${String(frame).padStart(3, "0")}.png`
      : `maya/idle/${String((frame - WAVE) % IDLE).padStart(3, "0")}.png`;
  return <Img src={staticFile(src)} style={{ width: size, height: size }} />;
};
