// Inter Tight for every word of English; Noto for each script.
import { loadFont as inter } from "@remotion/google-fonts/InterTight";
import { loadFont as bengali } from "@remotion/google-fonts/NotoSansBengali";
import { loadFont as devanagari } from "@remotion/google-fonts/NotoSansDevanagari";
import { loadFont as gujarati } from "@remotion/google-fonts/NotoSansGujarati";
import { loadFont as kannada } from "@remotion/google-fonts/NotoSansKannada";
import { loadFont as malayalam } from "@remotion/google-fonts/NotoSansMalayalam";
import { loadFont as oriya } from "@remotion/google-fonts/NotoSansOriya";
import { loadFont as tamil } from "@remotion/google-fonts/NotoSansTamil";
import { loadFont as telugu } from "@remotion/google-fonts/NotoSansTelugu";
import { loadFont as urdu } from "@remotion/google-fonts/NotoNastaliqUrdu";

export const display = inter("normal", {
  weights: ["500", "600", "700", "800"],
  subsets: ["latin"],
}).fontFamily;

// Every script loader takes the same options; only the weight matters here.
type Loader = (style: "normal", options: { weights: "600"[] }) => { fontFamily: string };
const semibold = (load: unknown) => (load as Loader)("normal", { weights: ["600"] }).fontFamily;

export const scripts = {
  bengali: semibold(bengali),
  devanagari: semibold(devanagari),
  gujarati: semibold(gujarati),
  kannada: semibold(kannada),
  malayalam: semibold(malayalam),
  oriya: semibold(oriya),
  tamil: semibold(tamil),
  telugu: semibold(telugu),
  urdu: semibold(urdu),
} as const;

export type Script = keyof typeof scripts;
