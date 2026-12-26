// What prepare.rb measured about each recording: its taps and audio starts.
import cards from "../public/footage/cards.json";
import league from "../public/footage/league.json";
import lesson from "../public/footage/lesson.json";
import mistake from "../public/footage/mistake.json";
import script from "../public/footage/script.json";
import match from "../public/footage/match.json";
import story from "../public/footage/story.json";
import typed from "../public/footage/typed.json";
import words from "../public/footage/words.json";

export type Point = { t: number; x: number; y: number };
export type Tap = Point & { label?: string; path?: Point[] };
export type Clip = {
  size: number[];
  duration: number;
  taps: Tap[];
  plays: { t: number; from: number }[];
};

export const CLIPS: Record<string, Clip> = { cards, league, lesson, match, mistake, script, story, typed, words };
