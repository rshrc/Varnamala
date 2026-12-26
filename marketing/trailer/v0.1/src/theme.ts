// The one place colours, type, easing and springs are decided.
import { Easing } from "remotion";

export const theme = {
  colors: {
    // Light scenes: the product.
    light: "#F5F5F7",
    lightGlow: "#FFFFFF",
    ink: "#1D1D1F",
    inkDim: "#6E6E73",
    // Dark scenes: the argument.
    dark: "#0A0A0C",
    darkGlow: "#1B1C24",
    paper: "#F5F5F7",
    paperDim: "#8E8E93",
    // The app's blue: the hero, once per frame.
    hero: "#2F7BF6",
    heroSoft: "rgba(47, 123, 246, 0.16)",
    // What we refuse, struck through.
    strike: "#FF453A",
    bezel: "#0E0E10",
    shadow: "rgba(16, 24, 40, 0.28)",
  },
  ease: {
    out: Easing.bezier(0.16, 1, 0.3, 1),
    inOut: Easing.bezier(0.83, 0, 0.17, 1),
    in: Easing.bezier(0.7, 0, 0.84, 0),
  },
  spring: {
    snappy: { damping: 14, stiffness: 160, mass: 0.6 },
    smooth: { damping: 20, stiffness: 90, mass: 1 },
    gentle: { damping: 26, stiffness: 70, mass: 1 },
  },
  size: {
    headline: 92,
    sub: 34,
    phoneHeight: 880,
  },
} as const;

export type Mode = "light" | "dark";
