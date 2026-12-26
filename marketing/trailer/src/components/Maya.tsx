// Maya, from the app's own Rive file, as frames.
import React from "react";
import { Img, interpolate, spring, staticFile, useCurrentFrame, useVideoConfig } from "remotion";
import { MAYA_FRAMES, type MayaAction } from "../timeline";
import { theme } from "../theme";

const frameOf = (action: MayaAction, i: number) =>
  staticFile(`maya/${action}/${String(i).padStart(3, "0")}.png`);

/** An action, then idling for as long as she stays (the end card). */
export const Maya: React.FC<{ size: number; delay: number; action?: MayaAction }> = ({
  size,
  delay,
  action = "wave",
}) => {
  const frame = useCurrentFrame() - delay;
  if (frame < 0) return <div style={{ width: size, height: size }} />;
  const length = MAYA_FRAMES[action];
  const src = frame < length ? frameOf(action, frame) : frameOf("idle", (frame - length) % MAYA_FRAMES.idle);
  return <Img src={src} style={{ width: size, height: size }} />;
};

/** A cameo: pops in, plays one action through, and goes. `at` is in seconds. */
export const MayaCameo: React.FC<{ action: MayaAction; at: number; size: number }> = ({ action, at, size }) => {
  const now = useCurrentFrame();
  const { fps } = useVideoConfig();
  const start = Math.round(at * fps);
  const length = MAYA_FRAMES[action];
  const frame = now - start;
  if (frame < -2 || frame > length + 12) return null;
  const pop = spring({ frame: frame + 2, fps, config: theme.spring.snappy });
  const leave = interpolate(frame, [length, length + 10], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
    easing: theme.ease.in,
  });
  return (
    <div
      style={{
        width: size,
        height: size,
        opacity: pop * (1 - leave),
        transform: `translateY(${interpolate(pop, [0, 1], [60, 0]) + leave * 40}px) scale(${interpolate(pop, [0, 1], [0.7, 1]) - leave * 0.1})`,
        transformOrigin: "50% 90%",
        filter: "drop-shadow(0 24px 30px rgba(16,24,40,0.22))",
      }}
    >
      <Img src={frameOf(action, Math.min(Math.max(frame, 0), length - 1))} style={{ width: size, height: size }} />
    </div>
  );
};
