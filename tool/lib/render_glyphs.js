// Renders letters to small grey bitmaps, for tool/draft_strokes.rb.
//
//   node tool/lib/render_glyphs.js <font.ttf> <size> <letter>...
//
// A headless browser does the drawing because it shapes Indic text properly:
// a Tamil pulli or a Malayalam conjunct is placed by the font's own rules,
// which a bare outline reader gets wrong. Each letter is scaled to fit the
// middle of a size x size square, the box the tracing pad's 100 units map to.
// Prints JSON: { letter: base64 of size*size bytes, 0 white .. 255 ink }.
//
// An argument `full=base` (க்=க) draws both, placed and scaled by the full
// letter, and prints both: the difference between them is the mark alone,
// even where the font joins it to the letter.
const path = require('path');
const { chromium } = require(path.join(__dirname, '../../node_modules/playwright'));
const fs = require('fs');

(async () => {
  const [font, size, ...letters] = process.argv.slice(2);
  const browser = await chromium.launch({ args: ['--mute-audio'] });
  const page = await browser.newPage();
  const data = fs.readFileSync(font).toString('base64');
  const out = await page.evaluate(async ({ data, size, letters }) => {
    const face = new FontFace('Glyphs', `url(data:font/ttf;base64,${data})`);
    document.fonts.add(await face.load());
    const result = {};
    for (const arg of letters) {
      const [letter, base] = arg.split('=');
      const canvas = document.createElement('canvas');
      canvas.width = canvas.height = size;
      const ctx = canvas.getContext('2d');
      ctx.font = `${size}px Glyphs`;
      const m = ctx.measureText(letter);
      const w = m.actualBoundingBoxLeft + m.actualBoundingBoxRight;
      const h = m.actualBoundingBoxAscent + m.actualBoundingBoxDescent;
      // The letter fills 8..92 of the 100-unit square on its longer side.
      const scale = Math.min(0.84 * size / w, 0.84 * size / h);
      ctx.fillStyle = '#fff';
      ctx.fillRect(0, 0, size, size);
      ctx.translate(size / 2, size / 2);
      ctx.scale(scale, scale);
      ctx.translate(-(m.actualBoundingBoxRight - m.actualBoundingBoxLeft) / 2,
        (m.actualBoundingBoxAscent - m.actualBoundingBoxDescent) / 2);
      const draw = (text) => {
        ctx.save();
        ctx.setTransform(1, 0, 0, 1, 0, 0);
        ctx.fillStyle = '#fff';
        ctx.fillRect(0, 0, size, size);
        ctx.restore();
        ctx.fillStyle = '#000';
        ctx.fillText(text, 0, 0);
        const pixels = ctx.getImageData(0, 0, size, size).data;
        const grey = new Uint8Array(size * size);
        for (let i = 0; i < grey.length; i++) grey[i] = 255 - pixels[i * 4];
        let binary = '';
        for (const byte of grey) binary += String.fromCharCode(byte);
        return btoa(binary);
      };
      result[letter] = draw(letter);
      if (base) result[`${letter}=${base}`] = draw(base);
    }
    return result;
  }, { data, size: Number(size), letters });
  process.stdout.write(JSON.stringify(out));
  await browser.close();
})().catch((e) => { console.error(e.message); process.exit(1); });
