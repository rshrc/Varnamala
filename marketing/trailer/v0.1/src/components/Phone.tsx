// A phone with a recording on its screen, and a fingertip where it was tapped.
import React from "react";
import { interpolate, OffthreadVideo, staticFile, useVideoConfig } from "remotion";
import { theme } from "../theme";
import { CLIPS, type Point, type Tap } from "../clips";
import { useSeconds } from "./Motion";

const ASPECT = 804 / 1748;
export const BEZEL = 13;

export const phoneWidth = (height: number) => Math.round((height - BEZEL * 2) * ASPECT) + BEZEL * 2;

export const PhoneFrame: React.FC<{ height: number; children: React.ReactNode }> = ({ height, children }) => {
  const width = phoneWidth(height);
  const radius = Math.round(width * 0.14);
  return (
    <div
      style={{
        position: "relative",
        width,
        height,
        borderRadius: radius,
        background: theme.colors.bezel,
        boxShadow: `0 60px 120px -30px ${theme.colors.shadow}, 0 18px 40px -12px rgba(16,24,40,0.18), inset 0 0 0 2px rgba(255,255,255,0.08)`,
      }}
    >
      <div
        style={{
          position: "absolute",
          inset: BEZEL,
          borderRadius: radius - BEZEL,
          overflow: "hidden",
          background: "#FFFFFF",
        }}
      >
        {children}
      </div>
    </div>
  );
};

/** One recording, starting `from` seconds in, with its taps drawn. */
export const Screen: React.FC<{ clip: string; from: number }> = ({ clip, from }) => {
  const { fps } = useVideoConfig();
  return (
    <>
      <OffthreadVideo
        src={staticFile(`footage/${clip}.mp4`)}
        trimBefore={Math.round(from * fps)}
        muted
        style={{ position: "absolute", inset: 0, width: "100%", height: "100%", objectFit: "cover" }}
      />
      <Touches clip={clip} from={from} />
    </>
  );
};

const along = (path: Point[], t: number): Point => {
  if (t <= path[0].t) return path[0];
  for (let i = 1; i < path.length; i++) {
    if (t <= path[i].t) {
      const a = path[i - 1];
      const b = path[i];
      const k = (t - a.t) / Math.max(b.t - a.t, 1e-6);
      return { t, x: a.x + (b.x - a.x) * k, y: a.y + (b.y - a.y) * k };
    }
  }
  return path[path.length - 1];
};

const Dot: React.FC<{ x: number; y: number; opacity: number; scale: number }> = ({ x, y, opacity, scale }) => (
  <div
    style={{
      position: "absolute",
      left: `${x * 100}%`,
      top: `${y * 100}%`,
      width: 46,
      height: 46,
      marginLeft: -23,
      marginTop: -23,
      borderRadius: "50%",
      background: "rgba(120,124,134,0.38)",
      border: "2px solid rgba(255,255,255,0.85)",
      boxShadow: "0 4px 14px rgba(0,0,0,0.18)",
      opacity,
      transform: `scale(${scale})`,
    }}
  />
);

const Ring: React.FC<{ x: number; y: number; p: number }> = ({ x, y, p }) => (
  <div
    style={{
      position: "absolute",
      left: `${x * 100}%`,
      top: `${y * 100}%`,
      width: 46,
      height: 46,
      marginLeft: -23,
      marginTop: -23,
      borderRadius: "50%",
      border: "2px solid rgba(120,124,134,0.6)",
      opacity: 1 - p,
      transform: `scale(${1 + p * 1.1})`,
    }}
  />
);

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

const Touch: React.FC<{ tap: Tap; t: number }> = ({ tap, t }) => {
  if (tap.path && tap.path.length > 1) {
    const first = tap.path[0].t;
    const last = tap.path[tap.path.length - 1].t;
    if (t < first - 0.25 || t > last + 0.3) return null;
    const at = along(tap.path, t);
    const opacity = interpolate(t, [first - 0.25, first, last, last + 0.3], [0, 1, 1, 0], clamp);
    return <Dot x={at.x} y={at.y} opacity={opacity} scale={0.9} />;
  }
  const dt = t - tap.t;
  if (dt < -0.35 || dt > 0.6) return null;
  const opacity = interpolate(dt, [-0.35, -0.15, 0.1, 0.3], [0, 1, 1, 0], { ...clamp, easing: theme.ease.out });
  const scale = interpolate(dt, [-0.35, -0.05, 0.05, 0.3], [1.15, 1, 0.84, 0.95], clamp);
  return (
    <>
      <Dot x={tap.x} y={tap.y} opacity={opacity} scale={scale} />
      {dt >= 0 && <Ring x={tap.x} y={tap.y} p={interpolate(dt, [0, 0.55], [0, 1], { ...clamp, easing: theme.ease.out })} />}
    </>
  );
};

const Touches: React.FC<{ clip: string; from: number }> = ({ clip, from }) => {
  const t = useSeconds() + from;
  const meta = CLIPS[clip];
  if (!meta) return null;
  return (
    <>
      {meta.taps.map((tap, i) => (
        <Touch key={i} tap={tap} t={t} />
      ))}
    </>
  );
};
