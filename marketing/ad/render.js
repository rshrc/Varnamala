// Renders the ad: every frame of composition.html at 60fps, piped into
// ffmpeg, plus the sound cue list mix.rb turns into the soundtrack.
//
//   node marketing/ad/render.js --stills 9,17.7,30   # a few frames to look at
//   node marketing/ad/render.js                       # the whole video
//   node marketing/ad/render.js --from 16 --to 20     # a stretch of it
const fs = require('fs');
const path = require('path');
const { spawn } = require('child_process');
const { chromium } = require('../../node_modules/playwright');
const { serve, ROOT } = require('./lib/server');

const HERE = __dirname;
const BUILD = path.join(HERE, 'build');
const FPS = 60;
const arg = (name) => {
  const i = process.argv.indexOf('--' + name);
  return i < 0 ? null : process.argv[i + 1];
};

function manifest() {
  const footage = {};
  for (const name of fs.readdirSync(path.join(BUILD, 'footage'))) {
    const file = path.join(BUILD, 'footage', name, 'frames.json');
    if (fs.existsSync(file)) footage[name] = JSON.parse(fs.readFileSync(file, 'utf8'));
  }
  const maya = {};
  for (const action of fs.readdirSync(path.join(BUILD, 'maya'))) {
    maya[action] = fs.readdirSync(path.join(BUILD, 'maya', action)).filter((f) => f.endsWith('.png')).length;
  }
  // Each recorded Kannada lesson line and its MP3.
  const recordings = {};
  const ledger = fs.readFileSync(path.join(ROOT, 'course_audio/kannada/recordings.yaml'), 'utf8');
  for (const m of ledger.matchAll(/^"(.+)":\s*"(.+)"$/gm)) recordings[m[1]] = m[2];
  return { footage, maya, recordings };
}

(async () => {
  const data = manifest();
  const { server, base } = await serve();
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1920, height: 1080 }, deviceScaleFactor: 1 });
  page.on('pageerror', (e) => console.error('page error:', e.message));
  await page.goto(base + '/marketing/ad/composition.html');
  await page.evaluate((m) => window.setup(m), data);

  const sound = await page.evaluate((m) => window.buildCues(m), data);
  fs.writeFileSync(path.join(BUILD, 'cues.json'), JSON.stringify(sound, null, 1));

  const stills = arg('stills');
  if (stills) {
    fs.mkdirSync(path.join(BUILD, 'stills'), { recursive: true });
    for (const t of stills.split(',').map(Number)) {
      await page.evaluate((x) => window.renderFrame(x), t);
      const file = path.join(BUILD, 'stills', `t${t.toFixed(2)}.png`);
      await page.screenshot({ path: file });
      console.log(file);
    }
  } else {
    const total = await page.evaluate(() => window.TOTAL);
    const from = Number(arg('from') || 0), to = Number(arg('to') || total);
    const out = path.join(BUILD, arg('out') || 'video.mp4');
    const ffmpeg = spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'image2pipe', '-framerate', String(FPS), '-i', '-',
      '-c:v', 'libx264', '-preset', 'slow', '-crf', '15', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', out],
    { stdio: ['pipe', 'inherit', 'inherit'] });
    const frames = Math.round((to - from) * FPS);
    const started = Date.now();
    for (let i = 0; i < frames; i++) {
      await page.evaluate((x) => window.renderFrame(x), from + i / FPS);
      const png = await page.screenshot({ type: 'png' });
      if (!ffmpeg.stdin.write(png)) await new Promise((r) => ffmpeg.stdin.once('drain', r));
      if (i % 300 === 0) console.log(`frame ${i}/${frames}, ${((Date.now() - started) / 1000).toFixed(0)}s`);
    }
    ffmpeg.stdin.end();
    await new Promise((r) => ffmpeg.on('close', r));
    console.log(out);
  }
  await browser.close();
  server.close();
})();
