// Entrances, exits and word reveals. Times are in seconds from the start of
// the enclosing Sequence; frames come from the composition's fps.
import React from "react";
import { interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { theme } from "../theme";
import { display } from "../fonts";

const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;

export const useSeconds = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  return frame / fps;
};

/** 0 to 1 by spring, starting at `delay` seconds. */
export const useRise = (delay: number, config: keyof typeof theme.spring = "smooth") => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  return spring({ frame: frame - delay * fps, fps, config: theme.spring[config] });
};

/** 1 to 0 over a third of a second from `at`: exits are quicker than entrances. */
export const useExit = (at: number | undefined, length = 0.33) => {
  const t = useSeconds();
  if (at === undefined) return 0;
  return interpolate(t, [at, at + length], [0, 1], { ...clamp, easing: theme.ease.in });
};

export const Entrance: React.FC<{
  delay?: number;
  exit?: number;
  rise?: number;
  style?: React.CSSProperties;
  children: React.ReactNode;
}> = ({ delay = 0, exit, rise = 36, style, children }) => {
  const p = useRise(delay);
  const out = useExit(exit);
  return (
    <div
      style={{
        opacity: p * (1 - out),
        transform: `translateY(${interpolate(p, [0, 1], [rise, 0]) - out * 24}px) scale(${interpolate(p, [0, 1], [0.96, 1])})`,
        ...style,
      }}
    >
      {children}
    </div>
  );
};

/** Word by word, three frames apart; `hero` is the one word in the hero colour. */
export const WordReveal: React.FC<{
  text: string;
  delay?: number;
  exit?: number;
  hero?: string;
  heroColor?: string;
  color: string;
  size: number;
  weight?: number;
  align?: "left" | "center";
  style?: React.CSSProperties;
}> = ({ text, delay = 0, exit, hero, heroColor = theme.colors.hero, color, size, weight = 700, align = "left", style }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();
  const out = useExit(exit);
  // "\n" marks a line break chosen by hand, so no line is left with one word.
  const lines = text.split("\n").map((line) => line.split(" "));
  let count = 0;
  return (
    <div
      style={{
        display: "flex",
        flexDirection: "column",
        alignItems: align === "center" ? "center" : "flex-start",
        fontFamily: display,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: "-0.015em",
        lineHeight: 1.06,
        color,
        opacity: 1 - out,
        transform: `translateY(${-out * 28}px)`,
        ...style,
      }}
    >
      {lines.map((words, row) => (
        <div
          key={row}
          style={{
            display: "flex",
            flexWrap: "wrap",
            justifyContent: align === "center" ? "center" : "flex-start",
            columnGap: Math.round(size * 0.24),
          }}
        >
          {words.map((word) => {
            const i = count++;
            const p = spring({ frame: frame - delay * fps - i * 3, fps, config: theme.spring.snappy });
            return (
              <span
                key={i}
                style={{
                  display: "inline-block",
                  opacity: p,
                  transform: `translateY(${interpolate(p, [0, 1], [size * 0.42, 0])}px)`,
                  color: word === hero ? heroColor : undefined,
                }}
              >
                {word}
              </span>
            );
          })}
        </div>
      ))}
    </div>
  );
};
