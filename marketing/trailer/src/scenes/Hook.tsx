// The hook: the lock other apps put on learning, ticking, then struck out,
// and the two others after it, quickly. Then "Not here."
import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Stage } from "../components/Layers";
import { WordReveal, useSeconds } from "../components/Motion";
import { display } from "../fonts";
import { theme } from "../theme";
import { REFUSED, T } from "../timeline";

// Seconds from the start of the film.
export const CARD_STRIKE = 1.35;
export const LINE_AT = (i: number) => 1.75 + i * 0.8;
export const STRIKE_AT = (i: number) => LINE_AT(i) + 0.45;
export const VERDICT_AT = 3.5;

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

const Strike: React.FC<{ at: number; width?: string }> = ({ at, width = "100%" }) => {
  const t = useSeconds();
  const p = interpolate(t, [at, at + 0.2], [0, 1], { ...clamp, easing: theme.ease.out });
  if (p <= 0) return null;
  return (
    <div
      style={{
        position: "absolute",
        left: -14,
        top: "52%",
        height: 8,
        borderRadius: 4,
        width: `calc(${width} * ${p} + 28px * ${p})`,
        background: theme.colors.strike,
        boxShadow: `0 0 24px ${theme.colors.strike}66`,
      }}
    />
  );
};

const BrokenHeart: React.FC<{ size: number }> = ({ size }) => (
  <svg width={size} height={size} viewBox="0 0 24 24">
    <path
      d="M12 21s-7.5-4.6-9.6-9.3C.9 8.3 3 4.5 6.7 4.5c2.1 0 3.5 1.2 4.3 2.4l-1.3 3.2 2.6 1.6-1.6 3.4 3.1-3.9-2.4-1.8 1.4-2.6c.8-.8 2-1.3 3.5-1.3 3.7 0 5.8 3.8 4.3 7.2C19.5 16.4 12 21 12 21z"
      fill={theme.colors.strike}
    />
  </svg>
);

// The card: a lock screen anyone who has used a language app will know.
const LockCard: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const t = frame / fps;
  const enter = spring({ frame, fps, config: theme.spring.snappy });
  const struck = interpolate(t, [CARD_STRIKE + 0.2, CARD_STRIKE + 0.45], [0, 1], { ...clamp, easing: theme.ease.in });
  const shake = t > CARD_STRIKE && t < CARD_STRIKE + 0.2 ? Math.sin(t * 90) * 6 : 0;
  const remaining = 5 * 3600 - 1 - Math.floor(t);
  const clock = `${Math.floor(remaining / 3600)}:${String(Math.floor((remaining % 3600) / 60)).padStart(2, "0")}:${String(remaining % 60).padStart(2, "0")}`;
  return (
    <div
      style={{
        position: "relative",
        display: "flex",
        alignItems: "center",
        gap: 34,
        padding: "48px 72px",
        borderRadius: 36,
        background: "rgba(255,255,255,0.06)",
        border: "1px solid rgba(255,255,255,0.10)",
        opacity: enter * (1 - struck),
        transform: `translateX(${shake}px) translateY(${struck * 60}px) scale(${interpolate(enter, [0, 1], [1.12, 1]) - struck * 0.06})`,
        filter: `blur(${interpolate(enter, [0, 1], [12, 0])}px)`,
      }}
    >
      <BrokenHeart size={150} />
      <div style={{ position: "relative" }}>
        <div style={{ fontFamily: display, fontSize: 100, fontWeight: 700, letterSpacing: "-0.02em", color: theme.colors.paper }}>
          Out of hearts.
        </div>
        <div style={{ fontFamily: display, fontSize: 44, fontWeight: 500, color: theme.colors.paperDim, fontVariantNumeric: "tabular-nums" }}>
          Next heart in {clock}
        </div>
        <Strike at={CARD_STRIKE} />
      </div>
    </div>
  );
};

const Refused: React.FC<{ text: string; index: number }> = ({ text, index }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const t = frame / fps;
  const p = spring({ frame: frame - LINE_AT(index) * fps, fps, config: theme.spring.snappy });
  const gone = interpolate(t, [STRIKE_AT(index) + 0.22, STRIKE_AT(index) + 0.38], [0, 1], { ...clamp, easing: theme.ease.in });
  if (t < LINE_AT(index) - 0.05 || gone >= 1) return null;
  return (
    <div
      style={{
        position: "absolute",
        fontFamily: display,
        fontSize: 92,
        fontWeight: 700,
        letterSpacing: "-0.02em",
        color: theme.colors.paper,
        opacity: p * (1 - gone),
        transform: `translateY(${interpolate(p, [0, 1], [50, 0]) - gone * 30}px) scale(${interpolate(p, [0, 1], [0.94, 1])})`,
      }}
    >
      <span style={{ position: "relative" }}>
        {text}
        <Strike at={STRIKE_AT(index)} />
      </span>
    </div>
  );
};

export const Hook: React.FC = () => (
  <Stage mode="dark" at={T.hook}>
    <AbsoluteFill style={{ justifyContent: "center", alignItems: "center" }}>
      <LockCard />
    </AbsoluteFill>
    <AbsoluteFill style={{ justifyContent: "center", alignItems: "center" }}>
      {REFUSED.map((text, i) => (
        <Refused key={text} text={text} index={i} />
      ))}
    </AbsoluteFill>
    <AbsoluteFill style={{ justifyContent: "center", alignItems: "center" }}>
      <WordReveal
        text="Not here."
        delay={VERDICT_AT}
        exit={T.title - 0.3}
        hero="here."
        color={theme.colors.paper}
        size={168}
        weight={800}
        align="center"
      />
    </AbsoluteFill>
  </Stage>
);
