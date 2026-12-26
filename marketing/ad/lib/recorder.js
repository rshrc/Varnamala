// Records the real app, running in a headless phone-sized browser, as a
// sequence of PNG frames with the time each was painted.
//
// Chrome's screencast sends a frame whenever the page repaints, so a still
// screen costs nothing and motion arrives at whatever rate Flutter manages.
// The render step later samples these by time, so uneven arrival is fine.
const fs = require('fs');
const path = require('path');
const { chromium } = require('../../../node_modules/playwright');

const APP = process.env.APP_URL || 'http://localhost:7357';

// An iPhone-sized window, drawn at twice the pixels so the phone in the
// video stays sharp at 1080p.
const VIEWPORT = { width: 402, height: 874 };
const SCALE = 2;

async function openApp() {
  const browser = await chromium.launch({
    ...(process.env.CHANNEL ? { channel: process.env.CHANNEL } : {}),
    // Story audio and letter sounds still play (the reader keeps time by
    // them), but never out of this machine's speakers.
    args: ['--mute-audio', '--autoplay-policy=no-user-gesture-required'],
  });
  const context = await browser.newContext({
    viewport: VIEWPORT,
    deviceScaleFactor: SCALE,
    hasTouch: false,
  });
  const page = await context.newPage();
  await page.addInitScript(() => {
    // The device voice would speak aloud even with audio muted.
    if (window.speechSynthesis) window.speechSynthesis.speak = () => {};
    // When each recording starts sounding, and from where in its file, so
    // the video can lay the same audio under the footage in sync.
    window.__plays = [];
    const play = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function () {
      const media = this;
      if (!media.__watched) {
        media.__watched = true;
        media.addEventListener('playing', () =>
          window.__plays.push({ wall: Date.now() / 1000, src: media.currentSrc, from: media.currentTime }),
        );
      }
      return play.call(this);
    };
  });
  return { browser, page };
}

// Flutter draws to a canvas; turning on its accessibility tree gives every
// button a DOM node, so steps can name what they press.
async function enableSemantics(page) {
  await page.evaluate(() => {
    const placeholder = document.querySelector('flt-semantics-placeholder');
    if (placeholder) placeholder.click();
  });
  await page.waitForTimeout(400);
}

async function go(page, route, settleMs = 6000) {
  await page.goto(APP + route, { waitUntil: 'load' });
  await page.waitForTimeout(settleMs);
  await enableSemantics(page);
}

// The centre of the first node whose label matches, in page coordinates.
async function find(page, label, { timeout = 8000 } = {}) {
  const deadline = Date.now() + timeout;
  while (Date.now() < deadline) {
    const box = await page.evaluate((source) => {
      const pattern = new RegExp(source);
      const nodes = [...document.querySelectorAll('flt-semantics, flt-semantics *')];
      const hit = nodes
        .filter((n) => pattern.test(((n.getAttribute('aria-label') || '') + ' ' + (n.childElementCount ? '' : n.textContent || '')).replace(/\s+/g, ' ').trim()))
        .map((n) => n.getBoundingClientRect())
        .filter((b) => b.width > 0 && b.height > 0)
        // The smallest match is the button itself, not a group around it.
        .sort((a, b) => a.width * a.height - b.width * b.height)[0];
      return hit ? { x: hit.x + hit.width / 2, y: hit.y + hit.height / 2 } : null;
    }, label);
    if (box) return box;
    await page.waitForTimeout(150);
  }
  throw new Error(`nothing labelled ${label}`);
}

// A tap that looks like one: the pointer travels there, presses, releases.
async function tap(page, label, { hold = 90 } = {}) {
  const { x, y } = typeof label === 'string' ? await find(page, label) : label;
  await page.mouse.move(x, y, { steps: 4 });
  await page.mouse.down();
  await page.waitForTimeout(hold);
  await page.mouse.up();
  return { x, y };
}

class Recording {
  constructor(page, name) {
    this.page = page;
    this.dir = path.join(__dirname, '..', 'build', 'footage', name);
    fs.rmSync(this.dir, { recursive: true, force: true });
    fs.mkdirSync(this.dir, { recursive: true });
    this.frames = [];
    this.taps = [];
  }

  async start() {
    this.session = await this.page.context().newCDPSession(this.page);
    this.session.on('Page.screencastFrame', async ({ data, metadata, sessionId }) => {
      const file = `${String(this.frames.length).padStart(5, '0')}.png`;
      fs.writeFileSync(path.join(this.dir, file), Buffer.from(data, 'base64'));
      this.frames.push({ file, t: metadata.timestamp });
      await this.session.send('Page.screencastFrameAck', { sessionId }).catch(() => {});
    });
    await this.session.send('Page.startScreencast', {
      format: 'png',
      maxWidth: VIEWPORT.width * SCALE,
      maxHeight: VIEWPORT.height * SCALE,
    });
    this.began = Date.now() / 1000;
  }

  // Taps are kept so the video can draw a finger where each landed.
  async tap(label, options) {
    const at = await tap(this.page, label, options);
    this.taps.push({ t: Date.now() / 1000 - this.began, x: at.x / VIEWPORT.width, y: at.y / VIEWPORT.height, label: typeof label === "string" ? label : null });
    return at;
  }

  async stop() {
    await this.session.send('Page.stopScreencast');
    await this.page.waitForTimeout(200);
    const t0 = this.frames.length ? this.frames[0].t : 0;
    const shift = this.frames.length ? t0 - this.began : 0;
    // Screencast timestamps and Date.now() are both wall-clock seconds.
    const plays = (await this.page.evaluate(() => window.__plays || [])).filter((p) => p.wall >= this.began);
    fs.writeFileSync(
      path.join(this.dir, 'frames.json'),
      JSON.stringify(
        {
          size: [VIEWPORT.width * SCALE, VIEWPORT.height * SCALE],
          frames: this.frames.map((f) => ({ file: f.file, t: +(f.t - t0).toFixed(4) })),
          // Tap times are on the wall clock; frame times start at the first frame.
          taps: this.taps.map((tp) => ({
            ...tp,
            t: +(tp.t - shift).toFixed(4),
            ...(tp.path ? { path: tp.path.map((p) => ({ ...p, t: +(p.t - shift).toFixed(4) })) } : {}),
          })),
          plays: plays.map((p) => ({ t: +(p.wall - t0).toFixed(4), src: p.src, from: +p.from.toFixed(4) })),
        },
        null,
        1,
      ),
    );
    const last = this.frames.at(-1);
    console.log(`${path.basename(this.dir)}: ${this.frames.length} frames over ${last ? (last.t - t0).toFixed(1) : 0}s`);
  }
}

module.exports = { openApp, go, find, tap, enableSemantics, Recording, VIEWPORT };
