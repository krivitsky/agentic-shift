#!/usr/bin/env node
// Kicker fit-to-width (AK 2026-11-30 21:39: "make as long as agentic shift, all langs").
// From tablet width up, each kicker sentence sits on one line and the longer one is
// exactly as wide as the one-line "Agentic Shift" title. Both scale with the viewport,
// so the fit is one number per locale: --kr = kicker font-size / title font-size.
// This script measures it in a real browser and writes manifesto/kicker-fit.json
// (read by build.js, which refuses a kicker text the fit wasn't measured for) and the
// --kr on public/<live>/index.html. Re-run after any kicker text change:
//   (cd public && npx serve -l 3480 .) &  node manifesto/fit-kicker.mjs http://localhost:3480
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url)), root = path.join(here, '..');
const PW = process.env.PLAYWRIGHT || '/Users/alexey/src/aidy/cron/node_modules/playwright/index.mjs';
const { chromium } = await import(PW);
const base = (process.argv[2] || 'http://localhost:3480').replace(/\/$/, '');
const live = JSON.parse(fs.readFileSync(path.join(here, 'live.json'), 'utf8')).live;
const langs = fs.readdirSync(path.join(here, 'content')).filter((f) => f.endsWith('.json')).map((f) => f.slice(0, -5)).sort();
const b = await chromium.launch(), p = await b.newPage({ viewport: { width: 1280, height: 800 } });
const out = {};
for (const l of langs) {
  const c = JSON.parse(fs.readFileSync(path.join(here, 'content', `${l}.json`), 'utf8'));
  const url = l === 'en' ? `${base}/${live}/` : `${base}${c.dir}`;
  await p.goto(url, { waitUntil: 'networkidle' }); await p.evaluate(() => document.fonts.ready);
  const r = await p.evaluate(() => {
    const k = document.querySelector('.kicker'), h = document.querySelector('h1');
    k.style.whiteSpace = 'nowrap'; k.style.contain = 'none';
    const ws = [...k.querySelectorAll('.kl')].map((s) => { s.style.display = 'inline-block'; const w = s.getBoundingClientRect().width; s.style.display = ''; return w; });
    h.style.whiteSpace = 'nowrap'; h.style.display = 'inline-block';
    return { kfs: parseFloat(getComputedStyle(k).fontSize), line: Math.max(...ws), hfs: parseFloat(getComputedStyle(h).fontSize), hw: h.getBoundingClientRect().width };
  });
  const kr = +((r.hw / r.hfs) / (r.line / r.kfs) * 0.998).toFixed(5);
  out[l] = { kr, kicker: c.hero.kicker };
  console.log(`${l} kr=${kr}  kicker at 641px: ${(kr * 0.11 * 641).toFixed(1)}px, at 1280: ${(kr * 140.8).toFixed(1)}px`);
}
await b.close();
fs.writeFileSync(path.join(here, 'kicker-fit.json'), JSON.stringify(out, null, 2) + '\n');
const vf = path.join(root, 'public', live, 'index.html'), v = fs.readFileSync(vf, 'utf8');
const nv = v.replace(/<p class="kicker"( style="--kr:[\d.]+")?>/, `<p class="kicker" style="--kr:${out.en.kr}">`);
if (nv === v && !v.includes(`--kr:${out.en.kr}"`)) throw new Error(`${vf}: no <p class="kicker"> to set --kr on`);
fs.writeFileSync(vf, nv);
console.log(`✓ kicker-fit.json written; --kr ${out.en.kr} set on public/${live}/index.html — now run node manifesto/build.js`);
