// When everything happens, in seconds. Cuts sit on the music's measured hits
// (public/audio/music.mp3: 4.85, 11.5, 16.85, 28.6, 40.05); scenes convert to
// frames with the composition's fps, never here.
import type { Script } from "./fonts";

export const FPS = 30;
export const TOTAL = 78;

export const T = {
  hook: 0,
  hookSwap: 2.55,
  langs: 4.85,
  title: 11.5,
  jab: 16.85,
  features: 23.0,
  values: 62.0,
  next: 67.2,
  end: 71.6,
} as const;

// A wipe begins just before its cut and is half-way across on the beat.
export const WIPE = 0.55;
export const LEAD = 0.18;

export type Side = "left" | "right";

export type Feature = {
  clip: string;
  // Where in the recording this shot starts.
  from: number;
  start: number;
  end: number;
  // Which side the phone stands on; the words take the other.
  side: Side;
  title: string;
  hero: string;
  sub: string;
  // Slides the screen up by this share of its height, to hide what is at the top.
  shift?: number;
};

export const FEATURES: Feature[] = [
  {
    clip: "mistake", from: 0.55, start: 23.0, end: 28.6, side: "right",
    title: "Mistakes never lock you out.", hero: "never",
    sub: "A wrong answer comes back for practice. Nothing is taken away.",
  },
  {
    clip: "lesson", from: 0.8, start: 28.6, end: 34.6, side: "left",
    title: "Real conversations from day one.", hero: "Real",
    sub: "Tap any word to see what it means.",
  },
  {
    clip: "typed", from: 1.0, start: 34.6, end: 40.05, side: "right",
    title: "Spell it your way.", hero: "your",
    sub: "We check the word, not the spelling.",
  },
  {
    clip: "script", from: 1.3, start: 40.05, end: 46.0, side: "left",
    title: "Write the real script.", hero: "script.",
    sub: "Every letter, stroke by stroke.",
  },
  {
    clip: "story", from: 5.4, start: 46.0, end: 55.0, side: "right",
    title: "Stories you can hear.", hero: "hear.",
    sub: "Every line recorded. Tap any word.",
  },
  {
    clip: "league", from: 0.6, start: 55.0, end: 58.6, side: "left",
    title: "Climb with people learning your language.", hero: "your",
    sub: "Leagues for each language.",
    // Past the demo board's header and its "invented learners" note.
    shift: 0.155,
  },
  {
    clip: "cards", from: 0.8, start: 58.6, end: 62.0, side: "right",
    title: "Review at the right moment.", hero: "right",
    sub: "Flashcards that space themselves.",
  },
];

export const LANGUAGES: { native: string; english: string; script: Script }[] = [
  { native: "অসমীয়া", english: "Assamese", script: "bengali" },
  { native: "বাংলা", english: "Bengali", script: "bengali" },
  { native: "ગુજરાતી", english: "Gujarati", script: "gujarati" },
  { native: "हिन्दी", english: "Hindi", script: "devanagari" },
  { native: "ಕನ್ನಡ", english: "Kannada", script: "kannada" },
  { native: "മലയാളം", english: "Malayalam", script: "malayalam" },
  { native: "मराठी", english: "Marathi", script: "devanagari" },
  { native: "नेपाली", english: "Nepali", script: "devanagari" },
  { native: "ଓଡ଼ିଆ", english: "Odia", script: "oriya" },
  { native: "संस्कृतम्", english: "Sanskrit", script: "devanagari" },
  { native: "தமிழ்", english: "Tamil", script: "tamil" },
  { native: "తెలుగు", english: "Telugu", script: "telugu" },
  { native: "اردو", english: "Urdu", script: "urdu" },
];

// What other apps put between you and the next lesson.
export const REFUSED = [
  "Out of hearts.",
  "Wait four hours, or upgrade.",
  "Watch an ad to keep going.",
];
