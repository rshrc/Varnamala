// Records the app footage the ad uses, one clip per scene, from the web
// build served at APP_URL (default http://localhost:7357).
//
//   node marketing/ad/capture.js            # every clip
//   node marketing/ad/capture.js lesson story
//
// Most clips are filmed signed in as the demo learner "Asha" (see
// lib/demo_learner.js): her streak, XP and progress are invented, so no real
// learner appears. Mint her token first:
//   cd admin && bun run scripts/demo-account.ts --token > ../marketing/ad/build/demo-token.txt
//
// Each clip lands in build/footage/<name>/ as PNG frames plus frames.json.
const fs = require('fs');
const path = require('path');
const { openApp, go, tap, find, Recording } = require('./lib/recorder');
const { signInAsDemoLearner, PROGRESS } = require('./lib/demo_learner');

const wait = (page, ms) => page.waitForTimeout(ms);
// Off every button, so nothing shows as hovered.
const rest = (page) => page.mouse.move(200, 720);

// Each letter's sound, from the app's own table, to play Letter Match well.
const soundOf = Object.fromEntries(
  [...fs.readFileSync(path.join(__dirname, '../../lib/courses/alphabets/kannada.dart'), 'utf8')
    .matchAll(/'([^']+)':\s*'([^']+)'/g)].map((m) => [m[1], m[2]]),
);

// ಅ's handwriting path, from the app's stroke table, in a 100-unit square.
function strokeOf(letter) {
  const source = fs.readFileSync(path.join(__dirname, '../../lib/courses/alphabets/kannada_strokes.dart'), 'utf8');
  const consts = Object.fromEntries([...source.matchAll(/const (_\w+) =\s*'([^']+)';/g)].map((m) => [m[1], m[2]]));
  const entry = source.match(new RegExp(`'${letter}':\\s*'([^']+)'`))[1];
  return entry.replace(/\$(_\w+)/g, (_, name) => consts[name]);
}

// Word Match's answers, tile meaning -> Kannada words, lowercased: the course
// dictionary and First words, each gloss cut the way the app cuts it for a
// tile (lib/courses/match/match_meaning.dart).
const meaningOf = (() => {
  const tile = (gloss) => gloss.replace(/\s*\([^)]*\)/g, " ").trim().split(/\s*[\/;,]\s*/)[0].trim().toLowerCase();
  const read = (file) => JSON.parse(fs.readFileSync(path.join(__dirname, "../../assets/courses", file), "utf8"));
  const labels = Object.fromEntries(read("concepts.json").concepts.map((c) => [c.id, c.label]));
  const pairs = Object.entries(read("kannada/dictionary.json")).map(([word, gloss]) => [tile(gloss), word.toLowerCase()]);
  for (const word of read("kannada/words.json").levels.flatMap((level) => level.words)) {
    pairs.push([tile(word.gloss || labels[word.concept] || word.concept), word.word.toLowerCase()]);
  }
  const map = new Map();
  for (const [english, kannada] of pairs) {
    if (!map.has(english)) map.set(english, new Set());
    map.get(english).add(kannada);
  }
  return map;
})();

// The Word Match board as it stands: each tile's text and centre.
const boardOf = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"]')].map((n) => {
    const b = n.getBoundingClientRect();
    return { text: (n.textContent || '').trim(), x: b.x + b.width / 2, y: b.y + b.height / 2, left: b.x < 150 };
  }).filter((t) => t.text && t.y > 90 && t.y < 640));

// Story progress: part-way through episode 1, the one drawn in Rive.
const storyProgress = {
  storyProgress_kn: JSON.stringify({
    episodes: { s1e01: { episode: 's1e01', line: 3, lines: 37, finished: false, watchedAt: '2026-12-23T21:05:00.000' } },
  }),
};

// Smooth wheel scrolling: `total` pixels over `ms`.
async function glide(page, total, ms, at = { x: 200, y: 500 }) {
  await page.mouse.move(at.x, at.y);
  const steps = Math.round(ms / 40);
  for (let i = 0; i < steps; i++) {
    // Ease in and out, so the scroll starts and lands gently.
    const a = 0.5 - 0.5 * Math.cos((Math.PI * i) / steps);
    const b = 0.5 - 0.5 * Math.cos((Math.PI * (i + 1)) / steps);
    await page.mouse.wheel(0, (b - a) * total);
    await wait(page, 40);
  }
}

const clips = {
  // The language picker, from Asha's home: thirteen languages, scrolled.
  async langs(page) {
    await go(page, '/', 9000);
    await rest(page);
    const rec = new Recording(page, 'langs');
    await rec.start();
    await wait(page, 900);
    await rec.tap({ x: 40, y: 30 });
    await rest(page);
    await wait(page, 1600);
    await glide(page, 1500, 3600);
    await wait(page, 900);
    await rec.stop();
  },

  // Asha's island path, scrolled from the top.
  async path(page) {
    await go(page, '/', 9000);
    await rest(page);
    const rec = new Recording(page, 'path');
    await rec.start();
    await wait(page, 1200);
    await glide(page, 760, 3800);
    await wait(page, 1000);
    await rec.stop();
  },

  // A picture, four words, the right one, the verdict.
  async words(page) {
    await go(page, '/showcase');
    await tap(page, 'First words lesson');
    await rest(page);
    await wait(page, 3000);
    const rec = new Recording(page, 'words');
    await rec.start();
    await wait(page, 1400);
    await rec.tap('^1 neeru');
    await wait(page, 900);
    await rec.tap('Check answer');
    await rest(page);
    await wait(page, 3200);
    await rec.stop();
  },

  // Asha's next lesson: a real exchange with a word looked up, then a
  // sentence built from tiles.
  async lesson(page) {
    await go(page, '/', 9000);
    await tap(page, '^Continue$');
    await rest(page);
    await wait(page, 3200);
    const rec = new Recording(page, 'lesson');
    await rec.start();
    await wait(page, 1200);
    // "Mysurinalli" -> in Mysuru. The pointer stays on the word, or the
    // meaning closes as it leaves.
    await rec.tap({ x: 150, y: 248 });
    await wait(page, 2200);
    await rec.tap({ x: 200, y: 408 });
    await wait(page, 900);
    await rec.tap('Check answer');
    await rest(page);
    await wait(page, 2600);
    await rec.tap('^Continue$');
    await rest(page);
    await wait(page, 1500);
    for (const word of ['^Nimma$', '^kutumba$', '^elli$', '^iddaare$']) {
      await rec.tap(word);
      await wait(page, 520);
    }
    await wait(page, 500);
    await rec.tap('Check answer');
    await rest(page);
    await wait(page, 3000);
    await rec.stop();
  },

  // Match Madness: Word Match against the clock, every pair right, quickly.
  async match(page) {
    await go(page, '/home/practice', 8000);
    await tap(page, '^Play$');
    await wait(page, 2000);
    const rec = new Recording(page, 'match');
    await rec.start();
    await wait(page, 700);
    await rec.tap({ x: 200, y: 511 });
    await rest(page);
    await wait(page, 1800);
    for (let made = 0; made < 9; made++) {
      // A matched pair is replaced and the column reshuffled: read the board
      // only once two reads agree, or the taps land on the old layout.
      let board = await boardOf(page);
      for (let tries = 0; tries < 20; tries++) {
        await wait(page, 120);
        const again = await boardOf(page);
        const same = JSON.stringify(again) === JSON.stringify(board);
        board = again;
        if (same) break;
      }
      const pairs = board.filter((t) => t.left).map((english) => {
        const answers = meaningOf.get(english.text.toLowerCase()) || new Set();
        return [english, board.find((t) => !t.left && answers.has(t.text.split(", ").pop().toLowerCase()))];
      }).filter(([, kannada]) => kannada).sort((a, b) => a[0].y - b[0].y);
      // A different row each time, as a person plays, not the top one over and over.
      const pair = pairs.length ? pairs[(made * 2) % pairs.length] : null;
      if (!pair) break;
      await rec.tap({ x: pair[0].x, y: pair[0].y });
      await wait(page, 260);
      await rec.tap({ x: pair[1].x, y: pair[1].y });
      await wait(page, 420);
    }
    await rest(page);
    await wait(page, 1500);
    await rec.stop();
  },

  // A wrong answer: marked, the right one lit up, and the lesson carries on.
  // Nothing is lost, nothing waits.
  async mistake(page) {
    await go(page, '/', 9000);
    await tap(page, '^Continue$');
    await rest(page);
    await wait(page, 3200);
    const rec = new Recording(page, 'mistake');
    await rec.start();
    await wait(page, 1000);
    await rec.tap({ x: 200, y: 333 });
    await wait(page, 800);
    await rec.tap('Check answer');
    await rest(page);
    await wait(page, 2600);
    await rec.tap('^Continue$');
    await rest(page);
    await wait(page, 1800);
    await rec.stop();
  },

  // Typed the way people write it, one n short, and accepted.
  async typed(page) {
    await go(page, '/', 9000);
    await tap(page, '^Continue$');
    await rest(page);
    await wait(page, 3200);
    const rec = new Recording(page, 'typed');
    await rec.start();
    await wait(page, 1400);
    await rec.tap({ x: 200, y: 365 });
    await rest(page);
    await wait(page, 400);
    await page.keyboard.type('chenagide', { delay: 150 });
    await wait(page, 700);
    await rec.tap('Check answer');
    await rest(page);
    await wait(page, 3200);
    await rec.stop();
  },

  // The Kannada script: a letter opened, then traced along its guide.
  async script(page) {
    await go(page, '/script', 8000);
    await rest(page);
    const rec = new Recording(page, 'script');
    await rec.start();
    await wait(page, 1300);
    await rec.tap({ x: 59, y: 290 });
    await rest(page);
    await wait(page, 1300);
    await rec.tap({ x: 294, y: 830 });
    await rest(page);
    await wait(page, 1500);
    // The guide square sits at (45.6, 237.3) and is 310.8 points wide.
    const points = await page.evaluate((d) => {
      const svg = document.createElementNS('http://www.w3.org/2000/svg', 'path');
      svg.setAttribute('d', d);
      const length = svg.getTotalLength();
      return Array.from({ length: 90 }, (_, i) => {
        const p = svg.getPointAtLength((length * i) / 89);
        return { x: 45.6 + p.x * 3.108, y: 237.3 + p.y * 3.108 };
      });
    }, strokeOf('ಅ'));
    await page.mouse.move(points[0].x, points[0].y, { steps: 6 });
    rec.taps.push({ t: Date.now() / 1000 - rec.began, x: points[0].x / 402, y: points[0].y / 874, label: 'stroke', path: [] });
    const stroke = rec.taps.at(-1);
    await page.mouse.down();
    for (const p of points) {
      await page.mouse.move(p.x, p.y);
      stroke.path.push({ t: +(Date.now() / 1000 - rec.began).toFixed(3), x: p.x / 402, y: p.y / 874 });
      await wait(page, 24);
    }
    await page.mouse.up();
    await rest(page);
    await wait(page, 1800);
    await rec.stop();
  },

  // Letter Match against the clock: every sound to its letter.
  async letters(page) {
    await go(page, '/showcase');
    await tap(page, 'Match Madness');
    await wait(page, 2000);
    await tap(page, 'Letter Match');
    await rest(page);
    await wait(page, 2500);
    const rec = new Recording(page, 'letters');
    await rec.start();
    await wait(page, 700);
    for (let round = 0; round < 2; round++) {
      const board = await page.evaluate(() =>
        [...document.querySelectorAll('flt-semantics[role=button]')]
          .map((n) => (n.getAttribute('aria-label') || n.textContent || '').trim())
          .filter((l) => l && l.length <= 4),
      );
      const letters = board.filter((l) => soundOf[l]);
      for (const letter of letters) {
        if (!board.includes(soundOf[letter])) continue;
        try {
          await find(page, `^${letter}$`, { timeout: 600 });
        } catch {
          continue;
        }
        try {
          await rec.tap(`^${soundOf[letter]}$`, { hold: 60 });
          await wait(page, 260);
          await rec.tap(`^${letter}$`, { hold: 60 });
        } catch {
          continue;
        }
        await wait(page, 480);
      }
      await wait(page, 1400);
    }
    await rec.stop();
  },

  // Flashcards: a word, its meaning, a rating, the next word.
  async cards(page) {
    await go(page, '/home/practice', 8000);
    await tap(page, 'Review');
    await wait(page, 1500);
    await tap(page, 'Learn new cards');
    await rest(page);
    await wait(page, 2000);
    const rec = new Recording(page, 'cards');
    await rec.start();
    await wait(page, 1100);
    await rec.tap('Show answer');
    await rest(page);
    await wait(page, 1700);
    await rec.tap('^Good');
    await rest(page);
    await wait(page, 1200);
    await rec.tap('Show answer');
    await rest(page);
    await wait(page, 1800);
    await rec.stop();
  },

  // The Stories shelf with Asha's episode waiting, then the episode itself,
  // with the recorded voices.
  async story(page) {
    await go(page, '/home/stories', 8000);
    await rest(page);
    const rec = new Recording(page, 'story');
    await rec.start();
    await wait(page, 1600);
    await rec.tap('^Continue$');
    await rest(page);
    await wait(page, 4500);
    await rec.tap('^(Continue|Start)$');
    await rest(page);
    await wait(page, 13000);
    await rec.stop();
  },

  // Finish a lesson, climb the board (invented learners).
  async league(page) {
    // The film mode starts its climb on its own, 0.9s after it opens.
    // Boot elsewhere, then route in-app, so the recording starts on the board
    // rather than on the loading screen.
    await go(page, '/showcase');
    await rest(page);
    const rec = new Recording(page, 'league');
    await rec.start();
    await page.evaluate(() => {
      history.pushState(null, '', '/league-lab?film=true');
      dispatchEvent(new PopStateEvent('popstate', { state: null }));
    });
    await wait(page, 5200);
    await rec.stop();
  },

  // Islands to galaxy.
  async theme(page) {
    await go(page, '/', 9000);
    await rest(page);
    const rec = new Recording(page, 'theme');
    await rec.start();
    await wait(page, 900);
    await rec.tap({ x: 366, y: 109 });
    await wait(page, 800);
    await rec.tap('^Orbit$');
    await rest(page);
    await wait(page, 1600);
    await glide(page, 500, 2600);
    await wait(page, 800);
    await rec.stop();
  },
};

// Which clips need Asha, and what progress she has for them.
const SIGNED = {
  langs: {}, path: {}, lesson: {}, mistake: {}, match: {}, cards: {}, theme: {},
  typed: { 'interactiveProgress.v1.kannada.introductions.stage': 2 },
  script: {},
  story: storyProgress,
};

(async () => {
  const names = process.argv.slice(2).length ? process.argv.slice(2) : Object.keys(clips);
  for (const name of names) {
    const { browser, page } = await openApp();
    try {
      if (SIGNED[name]) await signInAsDemoLearner(page, { progress: { ...PROGRESS, ...SIGNED[name] } });
      await clips[name](page);
    } catch (error) {
      console.error(`${name}: ${error.message}`);
      await page.screenshot({ path: path.join(__dirname, 'build', `failed_${name}.png`) });
    } finally {
      await browser.close();
    }
  }
})();
