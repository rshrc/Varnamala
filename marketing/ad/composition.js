// The Varnamala ad: a 92-second tour of the app, 1920x1080 at 60fps.
//
// Cut to the music (100 BPM, a bar every 2.4s from 0.02s): a soft build to
// the groove at 9.6s, lessons over the groove, the script traced in the dip
// at 43.2s, games and leagues on the lift at 48s, the story over the calm
// from 67.2s, and the end card on the final hit at 86.4s.
//
// Every frame is a pure function of time: render.js calls renderFrame(t)
// for t = 0, 1/60, 2/60 ... and screenshots the page. The same timeline
// lists the sound cues, which mix.rb lays under the picture.
'use strict';

const W = 1920, H = 1080, FPS = 60;
const C = {
  ink: '#0f1438', blue: '#2445dc', aqua: '#47f4c8', gold: '#ffd145', coral: '#ff6b6b',
  violet: '#5b3fd6', white: '#ffffff', night: '#05081c', galaxy: '#1b1d4d',
};

// ---------------------------------------------------------------- timing
const T = {
  meet: 5.6, groove: 9.6,
  langs: 9.6, path: 15.6, words: 21.0, convo: 26.4, build: 33.0, typed: 37.8,
  script: 42.6, dip: 43.2,
  letters: 48.0, league: 54.0, cards: 59.4, theme: 63.0,
  story: 67.2, storyPlay: 69.4, mistakes: 81.6, end: 86.4, total: 92.0,
};

// The phone's place: right of the words for the lessons, left for the games,
// right again for the story. It glides across at each change.
const RIGHT = 1330, LEFT = 590;
const SIDES = [
  { at: T.langs, x: RIGHT },
  { at: T.script, x: LEFT },
  { at: T.story, x: RIGHT },
];

// Background colour for each stretch, wiped in from the phone at each cut.
const SCENES = [
  { at: 0, bg: C.ink },
  { at: T.langs, bg: C.blue },
  { at: T.path, bg: C.aqua },
  { at: T.words, bg: C.gold },
  { at: T.convo, bg: C.blue },
  { at: T.build, bg: C.aqua },
  { at: T.typed, bg: C.coral },
  { at: T.script, bg: C.violet },
  { at: T.letters, bg: C.coral, rays: true },
  { at: T.league, bg: C.violet },
  { at: T.cards, bg: C.aqua },
  { at: T.theme, bg: C.galaxy },
  { at: T.story, bg: C.ink },
  { at: T.mistakes, bg: C.blue, rays: true },
  { at: T.end, bg: C.blue, rays: true },
];

// Which recording the phone shows, from when, and from where in it. `zoom`
// enlarges part of the screen: the league lab is filmed for its board, not
// its test-page header.
const CLIPS = [
  { name: 'langs', from: T.langs, to: T.path, offset: 0.3 },
  { name: 'path', from: T.path, to: T.words, offset: 0.6 },
  { name: 'words', from: T.words, to: T.convo, offset: 0.0 },
  { name: 'lesson', from: T.convo, to: T.build, offset: 0.4 },
  { name: 'lesson', from: T.build, to: T.typed, offset: 8.9 },
  { name: 'typed', from: T.typed, to: T.script, offset: 1.2 },
  { name: 'script', from: T.script, to: T.letters, offset: 2.2 },
  { name: 'letters', from: T.letters, to: T.league, offset: 0.6 },
  { name: 'league', from: T.league, to: T.cards, offset: 0.2, zoom: { scale: 1.17, cy: 0.5025 } },
  { name: 'cards', from: T.cards, to: T.theme, offset: 0.6, zoom: { scale: 1.12, cy: 0.447 } },
  { name: 'theme', from: T.theme, to: T.story, offset: 0.5 },
  { name: 'story', from: T.story, to: T.storyPlay, offset: 0.4 },
  { name: 'story', from: T.storyPlay, to: T.mistakes, offset: 6.3 },
];

// "Hello" in the scripts of the course languages, appearing one by one.
const HELLOS = [
  { at: 0.45, text: 'ನಮಸ್ಕಾರ', lang: 'Kannada', x: 470, y: 300, size: 108, rot: -4 },
  { at: 0.85, text: 'नमस्ते', lang: 'Hindi', x: 1440, y: 250, size: 100, rot: 3 },
  { at: 1.25, text: 'வணக்கம்', lang: 'Tamil', x: 930, y: 800, size: 92, rot: -2 },
  { at: 1.65, text: 'നമസ്കാരം', lang: 'Malayalam', x: 1530, y: 720, size: 84, rot: 4 },
  { at: 2.05, text: 'নমস্কার', lang: 'Bengali', x: 380, y: 740, size: 88, rot: 3 },
  { at: 2.45, text: 'నమస్కారం', lang: 'Telugu', x: 990, y: 210, size: 80, rot: -3 },
  { at: 2.85, text: 'નમસ્તે', lang: 'Gujarati', x: 1700, y: 470, size: 76, rot: -5 },
  { at: 3.25, text: 'ନମସ୍କାର', lang: 'Odia', x: 230, y: 500, size: 76, rot: 2 },
  { at: 3.65, text: 'नमस्कार', lang: 'Marathi', x: 1250, y: 940, size: 70, rot: 3 },
  { at: 4.05, text: 'آداب', lang: 'Urdu', x: 650, y: 960, size: 80, rot: -3 },
  { at: 4.45, text: 'নমস্কাৰ', lang: 'Assamese', x: 1660, y: 130, size: 64, rot: 4 },
  { at: 4.85, text: 'नमस्ते', lang: 'Nepali', x: 260, y: 130, size: 62, rot: -4 },
  { at: 5.25, text: 'नमः', lang: 'Sanskrit', x: 1820, y: 900, size: 62, rot: 5 },
];

// Headline beside the phone: big words, then a quieter line under them.
const L = 150, R = 1010;
const HEADLINES = [
  { in: T.meet + 0.5, out: T.groove, x: 1060, y: 330, size: 150, lines: [[['Meet', C.white]], [['Maya.', C.aqua]]] },
  { in: T.meet + 1.6, out: T.groove, x: 1066, y: 700, size: 50, sub: true, lines: [[['She', C.white], ['teaches', C.white], ['13', C.gold], ['languages.', C.white]]] },
];
// [scene start, end, x, lines of [word, colour], sub-line, its colour]
const COPY = [
  [T.langs, T.path, L, [[['13', C.gold], ['languages.', C.white]], [['Pick', C.white], ['yours.', C.white]]], 'Assamese to Urdu, all free.', C.aqua],
  [T.path, T.words, L, [[['One', C.ink], ['island', C.ink]], [['at', C.ink], ['a', C.ink], ['time.', C.blue]]], 'Short lessons. A streak to keep.', C.ink],
  [T.words, T.convo, L, [[['Start', C.ink], ['with', C.ink]], [['pictures.', C.blue]]], 'Every word, spoken in Kannada.', C.ink],
  [T.convo, T.build, L, [[['Real', C.white]], [['conversations.', C.aqua]]], 'Tap any word to see what it means.', C.white],
  [T.build, T.typed, L, [[['Build', C.ink]], [['sentences.', C.blue]]], 'Word by word, until it clicks.', C.ink],
  [T.typed, T.script, L, [[['Spell', C.white], ['it', C.white]], [['your', C.white], ['way.', C.ink]]], 'We check the word, not the spelling.', C.white],
  [T.script, T.letters, R, [[['Learn', C.white], ['the', C.white]], [['script.', C.aqua]]], 'Trace every letter, stroke by stroke.', C.white],
  [T.letters, T.league, R, [[['Race', C.white], ['the', C.white]], [['clock.', C.ink]]], 'Match Madness: letters and words.', C.white],
  [T.league, T.cards, R, [[['Climb', C.white], ['your', C.white]], [['league.', C.gold]]], 'With people learning your language.', C.white],
  [T.cards, T.theme, R, [[['Words', C.ink], ['that', C.ink]], [['stick.', C.blue]]], 'Hard ones come back sooner.', C.ink],
  [T.theme, T.story, R, [[['Make', C.white], ['it', C.white]], [['yours.', C.gold]]], 'Islands or a galaxy. Light or dark.', C.white],
  [T.story, T.mistakes, L, [[['Stories,', C.white]], [['fully', C.aqua], ['voiced.', C.aqua]]], 'Pick up right where you left off.', C.white],
];
for (const [from, to, x, lines, sub, subColor] of COPY) {
  HEADLINES.push({ in: from + 0.2, out: to, x, y: 250, size: 112, lines });
  HEADLINES.push({ in: from + 0.75, out: to, x: x + 4, y: 520, size: 44, sub: true, lines: [sub.split(' ').map((w) => [w, subColor])] });
}
HEADLINES.push(
  { in: T.mistakes + 0.1, out: T.end, x: W / 2, y: 300, size: 150, center: true, lines: [[['Mistakes', C.white], ['never', C.white]], [['lock', C.gold], ['you', C.gold], ['out.', C.gold]]] },
  { in: T.mistakes + 1.2, out: T.end, x: W / 2, y: 660, size: 50, center: true, sub: true, lines: [[['Learn', C.aqua], ['at', C.aqua], ['your', C.aqua], ['own', C.aqua], ['pace.', C.aqua]]] },
);

// Small tags that spell out what the phone just showed.
const CHIPS = [
  { in: T.words + 2.9, out: T.convo, x: L, y: 650, text: 'neeru  =  water', bg: C.white, fg: C.ink },
  { in: T.convo + 1.4, out: T.build, x: L, y: 650, text: 'Mysurinalli  =  in Mysuru', bg: C.white, fg: C.ink },
  { in: T.build + 3.7, out: T.typed, x: L, y: 650, text: 'Nimma kutumba elli iddaare?', bg: C.white, fg: C.ink, size: 38 },
  { in: T.typed + 3.1, out: T.script, x: L, y: 650, text: 'chenagide  ✓  chennagide', bg: C.white, fg: C.ink },
  { in: T.script + 2.6, out: T.letters, x: R, y: 650, text: 'ಅ  =  a', bg: C.white, fg: C.ink },
  { in: T.story + 0.6, out: T.mistakes, x: L, y: 650, text: 'Dev haggles for an auto, in Kannada', bg: C.aqua, fg: C.ink, size: 38 },
];

// Maya: which action plays when, where she stands, how big.
const MAYA = [
  { from: T.meet, to: T.groove, action: 'wave', x: 600, y: 560, size: 700, enter: 'pop', exit: 'flyaway' },
  { from: T.words + 2.9, to: T.convo, action: 'correct', x: 360, y: 860, size: 360, enter: 'pop', exit: 'drop' },
  { from: T.typed + 3.1, to: T.script, action: 'biceps', x: 360, y: 860, size: 360, enter: 'pop', exit: 'drop' },
  { from: T.script + 0.4, to: T.letters, action: 'glasses', x: 1560, y: 860, size: 360, enter: 'pop', exit: 'drop' },
  { from: T.letters + 0.3, to: T.letters + 2.4, action: 'match_madness', x: 1560, y: 860, size: 360, enter: 'pop' },
  { from: T.letters + 2.4, to: T.league, action: 'fire', x: 1560, y: 860, size: 360, exit: 'drop' },
  { from: T.league + 1.3, to: T.cards, action: 'league_up', x: 1560, y: 860, size: 360, enter: 'pop', exit: 'drop' },
  { from: T.theme + 1.7, to: T.story, action: 'spin', x: 1560, y: 860, size: 360, enter: 'pop', exit: 'drop' },
  { from: T.mistakes + 0.6, to: T.end, action: 'xp_spin', x: W / 2, y: 900, size: 300, enter: 'pop' },
  { from: T.end, to: T.end + 2.4, action: 'super_call', x: 560, y: 560, size: 700, enter: 'slam' },
  { from: T.end + 2.4, to: T.total + 1, action: 'wave', x: 560, y: 560, size: 700 },
];

// Confetti bursts: when, from where.
const BURSTS = [
  { at: T.groove, x: W / 2, y: H / 2, n: 120, power: 1.2 },
  { at: T.words + 2.75, x: RIGHT, y: 380, n: 50, power: 0.8 },
  { at: T.typed + 3.0, x: RIGHT, y: 380, n: 50, power: 0.8 },
  { at: T.letters, x: LEFT, y: 540, n: 90, power: 1.1 },
  { at: T.league + 1.3, x: LEFT, y: 480, n: 60, power: 0.9 },
  { at: T.mistakes + 0.6, x: W / 2, y: 520, n: 90, power: 1.1 },
  { at: T.end, x: 560, y: 560, n: 150, power: 1.4 },
];

// A short camera shake on the biggest hits.
const SHAKES = [T.groove, T.letters, T.end];

// ---------------------------------------------------------------- maths
const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v));
const prog = (t, a, d) => clamp((t - a) / d);
const easeOut = (p) => 1 - Math.pow(1 - p, 3);
const easeIn = (p) => p * p * p;
const easeInOut = (p) => (p < 0.5 ? 4 * p * p * p : 1 - Math.pow(-2 * p + 2, 3) / 2);
// A spring from 0 to 1 that overshoots and settles: the "pop".
const spring = (p, bounce = 1.6) => (p <= 0 ? 0 : p >= 1 ? 1 : 1 - Math.exp(-6 * p) * Math.cos(bounce * Math.PI * 2 * p * 0.9));
function rng(seed) {
  return () => {
    seed |= 0; seed = (seed + 0x6d2b79f5) | 0;
    let r = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    r = (r + Math.imul(r ^ (r >>> 7), 61 | r)) ^ r;
    return ((r ^ (r >>> 14)) >>> 0) / 4294967296;
  };
}
const $ = (id) => document.getElementById(id);
const style = (el, css) => Object.assign(el.style, css);

// ---------------------------------------------------------------- setup
let M; // manifest from render.js: footage frames, Maya frame counts
const tileEls = [], headlineEls = [], chipEls = [];
let endEls;

window.setup = async function setup(manifest) {
  M = manifest;
  for (const h of HELLOS) {
    const el = document.createElement('div');
    el.className = 'tile';
    el.style.fontSize = h.size + 'px';
    el.innerHTML = `${h.text}<small>${h.lang}</small>`;
    $('tiles').appendChild(el);
    tileEls.push(el);
  }
  for (const h of HEADLINES) {
    const el = document.createElement('div');
    el.className = 'headline' + (h.sub ? ' sub' : '');
    el.style.fontSize = h.size + 'px';
    const words = [];
    for (const line of h.lines) {
      const lineEl = document.createElement('span');
      lineEl.className = 'line';
      for (const [text, color] of line) {
        const w = document.createElement('span');
        w.className = 'word';
        w.textContent = text;
        w.style.color = color;
        lineEl.appendChild(w);
        words.push(w);
      }
      el.appendChild(lineEl);
    }
    $('headlines').appendChild(el);
    headlineEls.push({ el, words });
  }
  for (const c of CHIPS) {
    const el = document.createElement('div');
    el.className = 'chip';
    el.textContent = c.text;
    style(el, { background: c.bg, color: c.fg, fontSize: (c.size || 44) + 'px' });
    $('chips').appendChild(el);
    chipEls.push(el);
  }
  const end = $('end');
  end.innerHTML = `
    <div class="abs e0 wordmark">Varnamala</div>
    <div class="abs e1 tagline">Learn languages for free.</div>
    <div class="abs e2"><span class="cta">Try a lesson. No sign-up.</span></div>
    <div class="abs e3 url">varnamala.org</div>
    <div class="abs e4 langs">Assamese · Bengali · Gujarati · Hindi · Kannada · Malayalam · Marathi · Nepali · Odia · Sanskrit · Tamil · Telugu · Urdu</div>`;
  endEls = [0, 1, 2, 3, 4].map((i) => end.querySelector('.e' + i));
  await document.fonts.load('900 100px Nunito');
  await document.fonts.load('800 100px Nunito');
  await document.fonts.ready;
};

// ---------------------------------------------------------------- pieces
function sceneAt(t) {
  let i = 0;
  while (i + 1 < SCENES.length && SCENES[i + 1].at <= t) i++;
  return i;
}

function phoneX(t) {
  let x = SIDES[0].x;
  for (let i = 1; i < SIDES.length; i++) {
    const p = easeInOut(prog(t, SIDES[i].at - 0.15, 0.7));
    x = x + (SIDES[i].x - x) * p;
  }
  return x;
}

function drawBackground(t) {
  const i = sceneAt(t);
  const scene = SCENES[i];
  const prev = SCENES[Math.max(0, i - 1)];
  const hard = scene.at === T.end || i === 0;
  const p = hard ? 1 : easeInOut(prog(t, scene.at, 0.5));
  $('bgBase').style.background = p >= 1 ? scene.bg : prev.bg;
  const wipe = $('bgWipe');
  if (p >= 1) {
    wipe.style.opacity = 0;
  } else {
    const inPhone = scene.at >= T.langs && scene.at < T.mistakes;
    const [cx, cy] = inPhone ? [phoneX(t), 545] : [W / 2, H / 2];
    style(wipe, { opacity: 1, background: scene.bg, clipPath: `circle(${p * 2300}px at ${cx}px ${cy}px)` });
  }
  // Sunburst behind the biggest moments, turning slowly.
  const rays = $('rays');
  const on = scene.rays ? Math.min(1, prog(t, scene.at, 0.4)) : 0;
  rays.style.opacity = on * 0.14;
  if (on > 0) {
    const ctx = rays.getContext('2d');
    ctx.clearRect(0, 0, W, H);
    ctx.save();
    const [cx, cy] = scene.at === T.end ? [560, 560] : scene.at === T.letters ? [LEFT, 545] : [W / 2, 560];
    ctx.translate(cx, cy);
    ctx.rotate(t * 0.15);
    ctx.fillStyle = '#fff';
    for (let k = 0; k < 18; k++) {
      ctx.beginPath();
      ctx.moveTo(0, 0);
      ctx.arc(0, 0, 2600, (k / 18) * Math.PI * 2, ((k + 0.5) / 18) * Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }
  // Intro: a glow that breathes on the beat and grows toward the groove.
  if (t < T.groove) {
    const beat = (((t - 0.02) % 0.6) + 0.6) % 0.6;
    const glow = 0.3 + 0.2 * Math.exp(-beat * 8) + 0.45 * prog(t, 4, 5.6);
    $('bgBase').style.background = `radial-gradient(circle at 50% 52%, rgba(36,69,220,${glow}) 0%, ${C.ink} 64%)`;
  }
}

function drawTiles(t) {
  HELLOS.forEach((h, i) => {
    const el = tileEls[i];
    if (t < h.at || t > T.groove + 0.9) { el.style.opacity = 0; return; }
    let s = spring(prog(t, h.at, 0.5));
    let x = h.x, y = h.y, rot = h.rot, o = 1;
    // They drift gently while they wait, and step back when Maya arrives.
    x += Math.sin(t * 0.9 + i) * 6;
    y += Math.cos(t * 0.7 + i * 2) * 6;
    const back = easeInOut(prog(t, T.meet, 0.6));
    o = 1 - back * 0.8;
    s *= 1 - back * 0.12;
    // Then the groove blows them off the screen.
    if (t >= T.groove) {
      const p = prog(t, T.groove, 0.85);
      const dx = h.x - W / 2, dy = h.y - H / 2, len = Math.hypot(dx, dy) || 1;
      const push = easeIn(p) * 1600 + p * 300;
      x += (dx / len) * push; y += (dy / len) * push;
      rot += p * (i % 2 ? 160 : -160);
      o *= 1 - p * 0.3;
    }
    style(el, { opacity: o, transform: `translate(${x}px, ${y}px) translate(-50%, -50%) rotate(${rot}deg) scale(${s})` });
  });
}

function drawHeadlines(t) {
  HEADLINES.forEach((h, i) => {
    const { el, words } = headlineEls[i];
    if (t < h.in - 0.01 || t > h.out + 0.3) { el.style.opacity = 0; return; }
    el.style.opacity = 1;
    el.style.transform = `translate(${h.x}px, ${h.y}px)` + (h.center ? ' translateX(-50%)' : '');
    el.style.textAlign = h.center ? 'center' : 'left';
    // Sub-lines arrive as one, softly; headlines word by word.
    const step = h.sub ? 0.025 : 0.08;
    words.forEach((w, k) => {
      const pin = easeOut(prog(t, h.in + k * step, 0.35));
      const sIn = spring(prog(t, h.in + k * step, 0.55), 1.1);
      const pout = easeIn(prog(t, h.out - 0.2 + k * 0.02, 0.22));
      const y = (1 - sIn) * (h.sub ? 30 : 80) - pout * 100;
      style(w, { opacity: Math.min(pin, 1 - pout), transform: `translateY(${y}px) rotate(${h.sub ? 0 : (1 - pin) * -5}deg)` });
    });
  });
}

function drawChips(t) {
  CHIPS.forEach((c, i) => {
    const el = chipEls[i];
    if (t < c.in || t > c.out + 0.25) { el.style.opacity = 0; return; }
    const s = spring(prog(t, c.in, 0.5));
    const out = easeIn(prog(t, c.out - 0.18, 0.22));
    style(el, { opacity: 1 - out, transform: `translate(${c.x}px, ${c.y}px) scale(${s * (1 - out * 0.3)}) rotate(${(1 - s) * -6}deg)`, transformOrigin: '0 50%' });
  });
}

// The last footage frame painted at or before a clip time.
function frameAt(clip, ct) {
  const frames = M.footage[clip].frames;
  let lo = 0, hi = frames.length - 1;
  if (ct <= frames[0].t) return frames[0];
  while (lo < hi) {
    const mid = (lo + hi + 1) >> 1;
    if (frames[mid].t <= ct) lo = mid; else hi = mid - 1;
  }
  return frames[lo];
}

const pending = [];
function setImage(img, src) {
  if (img.dataset.src === src) return;
  img.dataset.src = src;
  img.src = src;
  pending.push(img.decode().catch(() => {}));
}

// Where a point on the recorded screen lands on the drawn screen, given
// the clip's zoom (null when it falls outside).
function onScreen(clip, x, y) {
  const z = clip.zoom;
  if (!z) return { x, y };
  const zy = 0.5 + (y - z.cy) * z.scale;
  const zx = 0.5 + (x - 0.5) * z.scale;
  return zx < 0 || zx > 1 || zy < 0 || zy > 1 ? null : { x: zx, y: zy };
}

function drawPhone(t) {
  const phone = $('phone');
  if (t < T.langs - 0.05 || t > T.mistakes + 0.5) { phone.style.opacity = 0; return; }
  const clip = CLIPS.find((c) => t >= c.from && t < c.to) || CLIPS[CLIPS.length - 1];
  const ct = t - clip.from + clip.offset;
  const frame = frameAt(clip.name, ct);
  const shot = $('shot');
  setImage(shot, `/marketing/ad/build/footage/${clip.name}/${frame.file}`);
  const z = clip.zoom;
  // Scale about the screen's centre, then move the chosen line to the middle.
  style(shot, {
    transformOrigin: '50% 50%',
    transform: z ? `translateY(${(0.5 - z.cy) * z.scale * 840}px) scale(${z.scale})` : 'none',
  });

  let x = phoneX(t), y = 545, s = 1, rot = 0;
  // Rises in on the groove, overshooting.
  const pin = spring(prog(t, T.langs, 0.7), 1.1);
  y += (1 - pin) * 1300;
  rot += (1 - pin) * -10;
  // A tilt as it glides between sides.
  for (const side of SIDES.slice(1)) {
    const d = t - (side.at - 0.15);
    if (d > 0 && d < 0.7) rot += Math.sin((d / 0.7) * Math.PI) * (side.x > LEFT ? 4 : -4);
  }
  // A small dip at each cut, with a flash on the screen.
  let flash = 0;
  for (const c of CLIPS.slice(1)) {
    const d = t - c.from;
    if (d > -0.12 && d < 0.3) {
      const k = Math.sin(clamp((d + 0.12) / 0.42) * Math.PI);
      s -= 0.05 * k;
      flash = Math.max(flash, Math.exp(-Math.abs(d) * 14) * 0.45);
    }
  }
  // Closer during the story, so its pictures and words read.
  const zoom = easeInOut(prog(t, T.story, 0.6)) - easeInOut(prog(t, T.mistakes - 0.4, 0.4));
  s += zoom * 0.1;
  // Gone as the last scene lands.
  const pout = easeIn(prog(t, T.mistakes - 0.05, 0.45));
  y += pout * 1400;
  rot += pout * 14;
  // A slow bob on the beat, so the phone never sits dead still.
  y += Math.sin(((t - 0.02) / 1.2) * Math.PI * 2) * 4 * (1 - zoom);
  style(phone, { opacity: 1, transform: `translate(${x - 209}px, ${y - 436}px) rotate(${rot}deg) scale(${s})` });
  $('flash').style.opacity = flash;

  // A fingertip where each recorded tap landed, and along a traced stroke.
  const taps = M.footage[clip.name].taps;
  const finger = $('finger'), ripple = $('ripple');
  finger.style.opacity = 0; ripple.style.opacity = 0;
  for (const tap of taps) {
    if (tap.path) {
      const first = tap.path[0], last = tap.path[tap.path.length - 1];
      if (ct >= first.t - 0.2 && ct <= last.t + 0.15) {
        const here = tap.path.filter((p) => p.t <= ct).pop() || first;
        const point = onScreen(clip, here.x, here.y);
        if (point) style(finger, { opacity: 0.95, left: point.x * 386 + 'px', top: point.y * 840 + 'px', transform: 'scale(0.85)' });
      }
      continue;
    }
    const point = onScreen(clip, tap.x, tap.y);
    if (!point) continue;
    const d = ct - tap.t;
    if (d > -0.2 && d < 0.14) {
      style(finger, { opacity: 1 - Math.abs(d) / 0.22, left: point.x * 386 + 'px', top: point.y * 840 + 'px', transform: `scale(${d < 0 ? 1 + -d : 0.85})` });
    }
    if (d >= 0 && d < 0.45) {
      const p = d / 0.45;
      style(ripple, { opacity: (1 - p) * 0.9, left: point.x * 386 + 'px', top: point.y * 840 + 'px', transform: `scale(${0.3 + easeOut(p) * 0.9})` });
    }
  }
}

function drawMaya(t) {
  const maya = $('maya');
  const seg = MAYA.find((m) => t >= m.from && t < m.to);
  if (!seg) { maya.style.opacity = 0; return; }
  const count = M.maya[seg.action];
  const idx = Math.min(count - 1, Math.floor((t - seg.from) * FPS));
  setImage(maya, `/marketing/ad/build/maya/${seg.action}/${String(idx).padStart(4, '0')}.png`);
  let x = seg.x, y = seg.y, s = seg.size / 640, rot = 0;
  const local = t - seg.from;
  if (seg.enter === 'pop') {
    const p = spring(prog(local, 0, 0.55), 1.3);
    s *= p; rot = (1 - p) * -18;
  }
  if (seg.enter === 'slam') {
    const p = spring(prog(local, 0, 0.45), 1.5);
    s *= 0.2 + 0.8 * p; y -= (1 - p) * 300;
  }
  if (seg.exit === 'flyaway') {
    const p = easeIn(prog(t, seg.to - 0.55, 0.55));
    x -= p * 900; y -= p * 900; s *= 1 - p * 0.5; rot = -p * 25;
  }
  if (seg.exit === 'drop') {
    const p = easeIn(prog(t, seg.to - 0.28, 0.28));
    y += p * 700;
  }
  s *= 1 + Math.sin((t * Math.PI * 2) / 1.2) * 0.008;
  style(maya, { opacity: 1, transform: `translate(${x - 320}px, ${y - 320}px) rotate(${rot}deg) scale(${s})` });
}

function drawEnd(t) {
  const end = $('end');
  if (t < T.end) { end.style.opacity = 0; return; }
  end.style.opacity = 1;
  const items = [
    { el: endEls[0], at: T.end + 0.15, x: 955, y: 240 },
    { el: endEls[1], at: T.end + 0.6, x: 962, y: 440 },
    { el: endEls[2], at: T.end + 1.1, x: 962, y: 560 },
    { el: endEls[3], at: T.end + 1.5, x: 964, y: 720 },
    { el: endEls[4], at: T.end + 1.9, x: 964, y: 830 },
  ];
  items.forEach(({ el, at, x, y }, i) => {
    const p = spring(prog(t, at, 0.55), 1.2);
    const o = clamp((t - at) / 0.12);
    const pulse = i === 2 ? 1 + Math.max(0, Math.sin(((t - at - 0.6) * Math.PI * 2) / 1.2)) * 0.035 * prog(t, at + 0.6, 0.2) : 1;
    style(el, { opacity: o, transform: `translate(${x}px, ${y + (1 - p) * 70}px) scale(${(0.7 + 0.3 * p) * pulse})`, transformOrigin: '0 50%' });
  });
}

const PALETTE = [C.gold, C.aqua, C.coral, '#ffffff', '#7b61ff', '#4dd2ff'];
function drawConfetti(t) {
  const canvas = $('confetti');
  const ctx = canvas.getContext('2d');
  ctx.clearRect(0, 0, W, H);
  BURSTS.forEach((b, bi) => {
    const age = t - b.at;
    if (age < 0 || age > 2.6) return;
    const r = rng(bi * 7919 + 13);
    for (let i = 0; i < b.n; i++) {
      const angle = r() * Math.PI * 2;
      const speed = (500 + r() * 1300) * b.power;
      const vx = Math.cos(angle) * speed, vy = Math.sin(angle) * speed - 500 * b.power;
      const drag = Math.exp(-age * 1.6);
      const travel = (1 - drag) / 1.6;
      const x = b.x + vx * travel;
      const y = b.y + vy * travel + 900 * age * age * 0.5;
      const spin = r() * 10 + age * (r() * 14 - 7);
      const w = 12 + r() * 14, h = 7 + r() * 8;
      ctx.save();
      ctx.globalAlpha = 1 - clamp((age - 1.6) / 1.0);
      ctx.translate(x, y);
      ctx.rotate(spin);
      ctx.scale(1, Math.cos(age * (6 + r() * 6) + i));
      ctx.fillStyle = PALETTE[i % PALETTE.length];
      if (i % 3 === 0) { ctx.beginPath(); ctx.arc(0, 0, h * 0.7, 0, Math.PI * 2); ctx.fill(); }
      else ctx.fillRect(-w / 2, -h / 2, w, h);
      ctx.restore();
    }
  });
}

function drawShake(t) {
  let dx = 0, dy = 0, s = 1;
  for (const at of SHAKES) {
    const d = t - at;
    if (d < 0 || d > 0.45) continue;
    const k = Math.exp(-d * 9);
    const r = rng(Math.floor(t * 60));
    dx += (r() - 0.5) * 26 * k; dy += (r() - 0.5) * 26 * k;
    s += 0.025 * k;
  }
  $('stage').style.transform = `translate(${dx}px, ${dy}px) scale(${s})`;
}

window.renderFrame = async function renderFrame(t) {
  pending.length = 0;
  drawBackground(t);
  drawTiles(t);
  drawHeadlines(t);
  drawChips(t);
  drawPhone(t);
  drawMaya(t);
  drawEnd(t);
  drawConfetti(t);
  drawShake(t);
  await Promise.all(pending);
};

// ---------------------------------------------------------------- sound
// Every sound and when it starts, in seconds. `gain` is linear.
window.buildCues = function buildCues(manifest) {
  M = manifest;
  const cues = [];
  const at = (t, file, gain = 1, extra = {}) => cues.push({ t: +t.toFixed(3), file, gain, ...extra });
  const fx = (name) => `marketing/ad/build/sounds/${name}.mp3`;
  const app = (name) => `assets/sounds/${name}.mp3`;
  const kn = (line) => `course_audio/kannada/audio/${manifest.recordings[line]}`;
  const clipAt = (from) => CLIPS.find((c) => c.from === from);
  const tapTime = (from, test) => {
    const clip = clipAt(from);
    const tap = manifest.footage[clip.name].taps.find((tp) => tp.t >= clip.offset && test(tp));
    return clip.from + tap.t - clip.offset;
  };

  HELLOS.forEach((h, i) => at(h.at, fx('pop'), 0.32 + (i % 3) * 0.05));
  at(T.meet, fx('boing'), 0.4);
  at(T.meet + 0.15, app('maya_call'), 0.75);
  at(6.1, fx('riser'), 0.4);
  at(T.groove, fx('swoosh_up'), 0.6);
  at(T.groove + 0.02, fx('slam'), 0.55);

  // Every visible tap, and a soft whoosh into each scene.
  for (const clip of CLIPS) {
    const data = manifest.footage[clip.name];
    for (const tap of data.taps) {
      const t = clip.from + tap.t - clip.offset;
      if (t >= clip.from && t < clip.to && !tap.path && onScreen(clip, tap.x, tap.y)) at(t, fx('tap'), 0.35);
    }
    if (clip.from > T.langs && clip.from !== T.storyPlay) at(clip.from - 0.1, fx('whoosh'), 0.32);
  }

  // Right answers: the app's own chime.
  const checks = [T.words, T.convo, T.build, T.typed].map((from) => tapTime(from, (tp) => /check/i.test(tp.label || '')));
  for (const t of checks) {
    at(t + 0.08, app('correct'), 0.7);
    at(t + 0.1, fx('sparkle'), 0.22);
  }
  // neeru, in the recorded Kannada voice, as the picture lesson accepts it.
  at(checks[0] + 0.5, kn('neeru'), 1.0);
  // The word looked up opens with a pop.
  at(tapTime(T.convo, () => true) + 0.05, fx('pop'), 0.4);

  // The traced letter: a whoosh as the pen goes down, its sound at the end.
  {
    const clip = clipAt(T.script);
    const stroke = manifest.footage.script.taps.find((tp) => tp.path);
    const end = clip.from + stroke.path[stroke.path.length - 1].t - clip.offset;
    at(clip.from + stroke.path[0].t - clip.offset, fx('swoosh_up'), 0.25);
    at(end + 0.05, fx('sparkle'), 0.45);
    at(end + 0.1, kn('ಅ'), 1.0);
  }

  // Letter Match: each letter read aloud as it is matched, Maya on fire.
  {
    const clip = clipAt(T.letters);
    at(clip.from + 0.2, fx('tick'), 0.22);
    at(clip.from + 2.2, fx('tick'), 0.22);
    for (const tap of manifest.footage.letters.taps) {
      const letter = (tap.label || '').replace(/[\^$]/g, '');
      if (!manifest.recordings[letter]) continue;
      const t = clip.from + tap.t - clip.offset + 0.05;
      if (t >= clip.from && t < clip.to - 0.2) at(t, kn(letter), 0.85);
    }
    at(T.letters + 2.4, app('maya_fire'), 0.6);
  }

  // The league climb.
  {
    const clip = clipAt(T.league);
    for (const tap of manifest.footage.league.taps) {
      const t = clip.from + tap.t - clip.offset;
      if (t < clip.from || t >= clip.to) continue;
      at(t + 0.1, fx('coins'), 0.45);
      at(t + 0.35, app('level_up_1'), 0.45);
    }
    at(T.league + 1.3, app('maya_league_up'), 0.55);
  }

  // Flashcards: a flip on each reveal.
  {
    const clip = clipAt(T.cards);
    for (const tap of manifest.footage.cards.taps) {
      const t = clip.from + tap.t - clip.offset;
      if (t >= clip.from && t < clip.to && /show/i.test(tap.label || '')) at(t + 0.05, fx('whoosh'), 0.3);
    }
  }

  // Islands to galaxy.
  {
    const orbit = tapTime(T.theme, (tp) => /orbit/i.test(tp.label || ''));
    at(orbit + 0.05, fx('swoosh_up'), 0.5);
    at(orbit + 0.15, fx('sparkle'), 0.5);
    at(T.theme + 1.7, app('maya_spin'), 0.5);
  }

  // The story: the scene's recorded take, laid where the reader played it.
  {
    const clip = clipAt(T.storyPlay);
    const plays = manifest.footage.story.plays.filter((p) => p.src.startsWith('blob:'));
    plays.forEach((p, i) => {
      const t = clip.from + p.t - clip.offset;
      const next = plays[i + 1];
      const until = next ? next.from : p.from + 4;
      if (t < clip.from - 0.01 || t >= clip.to) return;
      const length = Math.min(until - p.from, clip.to + 0.5 - t);
      at(t, 'assets/stories/dev-in-the-city/audio/kn/takes/s1e01-p2.mp3', 1.15, { from: +p.from.toFixed(3), length: +length.toFixed(3) });
    });
  }

  at(T.mistakes, fx('whoosh'), 0.45);
  at(T.mistakes + 0.1, fx('slam'), 0.6);
  at(T.mistakes + 0.62, app('maya_xp_spin'), 0.55);
  at(T.end, fx('slam'), 0.8);
  at(T.end + 0.05, app('maya_call'), 0.9);
  at(T.end + 0.2, fx('sparkle'), 0.45);
  at(T.end + 1.1, fx('pop'), 0.4);
  at(T.end + 1.5, fx('pop'), 0.35);

  return {
    cues,
    music: {
      file: 'marketing/ad/build/sounds/music.mp3',
      gain: 0.8,
      // Down under the story's voices.
      duck: [[T.storyPlay + 0.1, T.mistakes - 0.1, 0.28]],
    },
    duration: T.total,
  };
};

window.TOTAL = T.total;
