// The stack under and over every scene: mesh, grade, grain, vignette.
import React from "react";
import { AbsoluteFill, useCurrentFrame, useVideoConfig } from "remotion";
import { theme, type Mode } from "../theme";

/** `at` is the scene's start in the film, so the mesh drifts on across cuts. */
export const BgMesh: React.FC<{ mode: Mode; at?: number }> = ({ mode, at = 0 }) => {
  const { fps } = useVideoConfig();
  const frame = useCurrentFrame() + at * fps;
  const c = theme.colors;
  const base = mode === "light" ? c.light : c.dark;
  const glow = mode === "light" ? c.lightGlow : c.darkGlow;
  const tint = mode === "light" ? "rgba(47,123,246,0.07)" : "rgba(47,123,246,0.10)";
  const d1 = Math.sin(frame / 70) * 60;
  const d2 = Math.cos(frame / 90) * 50;
  return (
    <AbsoluteFill style={{ background: base, overflow: "hidden" }}>
      <div
        style={{
          position: "absolute", width: 1500, height: 1500, borderRadius: "50%",
          top: -700, left: -300 + d1, filter: "blur(60px)",
          background: `radial-gradient(circle, ${glow}, transparent 62%)`,
        }}
      />
      <div
        style={{
          position: "absolute", width: 1200, height: 1200, borderRadius: "50%",
          bottom: -650, right: -350 - d2, filter: "blur(80px)",
          background: `radial-gradient(circle, ${tint}, transparent 65%)`,
        }}
      />
    </AbsoluteFill>
  );
};

export const Grade: React.FC<{ mode: Mode }> = ({ mode }) => (
  <AbsoluteFill style={{ pointerEvents: "none" }}>
    <AbsoluteFill
      style={{
        backgroundColor: theme.colors.hero,
        mixBlendMode: "soft-light",
        opacity: mode === "light" ? 0.05 : 0.12,
      }}
    />
    <AbsoluteFill
      style={{
        background:
          mode === "light"
            ? "linear-gradient(180deg, rgba(0,0,0,0.02), transparent 30%, transparent 75%, rgba(0,0,0,0.05))"
            : "linear-gradient(180deg, rgba(0,0,0,0.25), transparent 30%, transparent 70%, rgba(0,0,0,0.35))",
      }}
    />
  </AbsoluteFill>
);

const NOISE = `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='220' height='220'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.9' numOctaves='2'/%3E%3C/filter%3E%3Crect width='220' height='220' filter='url(%23n)' opacity='0.5'/%3E%3C/svg%3E")`;

export const Grain: React.FC<{ mode: Mode }> = ({ mode }) => {
  const frame = useCurrentFrame();
  return (
    <AbsoluteFill
      style={{
        pointerEvents: "none",
        backgroundImage: NOISE,
        backgroundSize: "220px",
        backgroundPosition: `${(frame * 7) % 220}px ${(frame * 13) % 220}px`,
        opacity: mode === "light" ? 0.035 : 0.06,
        mixBlendMode: mode === "light" ? "multiply" : "overlay",
      }}
    />
  );
};

export const Vignette: React.FC<{ mode: Mode }> = ({ mode }) => (
  <AbsoluteFill
    style={{
      pointerEvents: "none",
      background: `radial-gradient(ellipse at center, transparent 58%, rgba(0,0,0,${mode === "light" ? 0.08 : 0.4}) 100%)`,
    }}
  />
);

/** A whole scene: background, content, then grade, grain and vignette on top. */
export const Stage: React.FC<{ mode: Mode; at?: number; children: React.ReactNode }> = ({ mode, at, children }) => (
  <AbsoluteFill>
    <BgMesh mode={mode} at={at} />
    {children}
    <Grade mode={mode} />
    <Grain mode={mode} />
    <Vignette mode={mode} />
  </AbsoluteFill>
);
