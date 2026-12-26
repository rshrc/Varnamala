// When everything happens, in seconds. Cuts sit on the music's measured hits
// (public/audio/music.mp3: 4.85, 11.5, 16.85, 21.65, 28.6, 40.05); scenes
// convert to frames with the composition's fps, never here.
import type { Script } from "./fonts";

export const FPS = 30;
export const TOTAL = 76.5;

export const T = {
  hook: 0,
  title: 4.85,
  langs: 8.6,
  features: 11.5,
  values: 60.6,
  next: 65.2,
  end: 69.6,
} as const;

// A wipe begins just before its cut and is half-way across on the beat.
export const WIPE = 0.55;
export const LEAD = 0.18;

// Maya's actions, drawn by the app's Rive runtime, and how many frames each
// runs at 30fps (see prepare.rb).
export const MAYA_FRAMES = {
  wave: 72, idle: 60, super_call: 90, correct: 60, fire: 72, match_madness: 72,
  glasses: 72, league_up: 72, biceps: 72, spin: 60, xp_spin: 72,
} as const;
export type MayaAction = keyof typeof MAYA_FRAMES;

export type Feature = {
  clip: string;
  // Where in the recording this shot starts.
  from: number;
  start: number;
  end: number;
  title: string;
  hero: string;
  sub: string;
  // Slides the screen up by this share of its height, to hide what is at the top.
  shift?: number;
  // Maya beside the phone, reacting, from `at` seconds into the film.
  maya?: { action: MayaAction; at: number; sound?: string };
};

export const FEATURES: Feature[] = [
  {
    clip: "mistake", from: 0.55, start: 11.5, end: 16.85,
    title: "Mistakes never lock you out.", hero: "never",
    sub: "A wrong answer comes back for practice. Nothing is taken away.",
    maya: { action: "biceps", at: 13.7 },
  },
  {
    clip: "words", from: 0.9, start: 16.85, end: 21.65,
    title: "Start with pictures.", hero: "pictures.",
    sub: "Sixty first words, before a single sentence.",
    maya: { action: "correct", at: 18.7 },
  },
  {
    clip: "lesson", from: 0.8, start: 21.65, end: 28.6,
    title: "Real conversations from day one.", hero: "Real",
    sub: "Tap any word to see what it means.",
  },
  {
    clip: "typed", from: 1.0, start: 28.6, end: 33.4,
    title: "Spell it your way.", hero: "your",
    sub: "We check the word, not the spelling.",
    maya: { action: "xp_spin", at: 31.9, sound: "maya_xp_spin" },
  },
  {
    clip: "match", from: 4.2, start: 33.4, end: 40.05,
    title: "Race the clock.", hero: "clock.",
    sub: "Match Madness: pair words before time runs out.",
    maya: { action: "match_madness", at: 33.8 },
  },
  {
    clip: "script", from: 1.3, start: 40.05, end: 45.6,
    title: "Write the real script.", hero: "script.",
    sub: "Every letter, stroke by stroke.",
    maya: { action: "glasses", at: 40.6 },
  },
  {
    // Ends where a line of the take ends, never mid-word.
    clip: "story", from: 6.0, start: 45.6, end: 53.0,
    title: "Stories you can hear.", hero: "hear.",
    sub: "Every line recorded. Tap any word.",
  },
  {
    clip: "league", from: 0.5, start: 53.0, end: 57.0,
    title: "Climb with people learning your language.", hero: "your",
    sub: "Leagues for each language.",
    // The league lab in film mode (`/league-lab?film=true`): the climb plays itself.
    maya: { action: "league_up", at: 54.7, sound: "maya_league_up" },
  },
  {
    clip: "cards", from: 0.8, start: 57.0, end: 60.6,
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

// What other apps put between you and the next lesson, struck out in the hook
// after the "out of hearts" card.
export const REFUSED = ["Upgrade to keep going.", "Watch an ad to continue."];
