#!/usr/bin/env node
// Structured-data gate (AK 2026-11-30, "make sure SEO works"): every JSON-LD block on
// the live pages must parse, and every Event / EventSeries needs the fields Google's
// event rich result requires (name, startDate for Event, location; url recommended).
// Archived version pages (/v1 /v2 /v3 /v12) are exempt. Exits 1 on any problem.
const fs = require('fs'), path = require('path');
const root = path.resolve(process.argv[2] || path.join(__dirname, '..'));
const pub = path.join(root, 'public');
const walk = (d) => fs.readdirSync(d, { withFileTypes: true }).flatMap((e) => e.isDirectory() ? walk(path.join(d, e.name)) : [path.join(d, e.name)]);
const errs = []; let blocks = 0, events = 0;
const nodes = (x) => (Array.isArray(x) ? x.flatMap(nodes) : x && typeof x === 'object' ? [x, ...(x['@graph'] ? nodes(x['@graph']) : [])] : []);
const iso = /^\d{4}-\d{2}-\d{2}(T[\d:.]+(Z|[+-]\d{2}:?\d{2})?)?$/;
for (const f of walk(pub).filter((f) => f.endsWith('.html') && !/\/public\/v(1|2|3|12)\//.test(f))) {
  const rel = path.relative(root, f), s = fs.readFileSync(f, 'utf8');
  for (const m of s.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g)) {
    blocks++; let j;
    try { j = JSON.parse(m[1]); } catch (e) { errs.push(`${rel}: JSON-LD does not parse (${e.message})`); continue; }
    for (const n of nodes(j)) {
      const t = [].concat(n['@type'] || []);
      if (!t.some((x) => x === 'Event' || x === 'EventSeries')) continue;
      events++;
      const need = t.includes('Event') ? ['name', 'startDate', 'location', 'url'] : ['name', 'location', 'url'];
      for (const k of need) if (!n[k]) errs.push(`${rel}: ${t} "${n.name || '?'}" lacks ${k}`);
      for (const k of ['startDate', 'endDate']) if (n[k] && !iso.test(n[k])) errs.push(`${rel}: ${t} "${n.name}" ${k} "${n[k]}" is not ISO 8601`);
      if (n.endDate && n.startDate && n.endDate < n.startDate) errs.push(`${rel}: ${t} "${n.name}" ends before it starts`);
      const loc = n.location || {};
      if (loc['@type'] === 'Place' && !(loc.address && (loc.address.addressLocality || loc.address.streetAddress))) errs.push(`${rel}: ${t} "${n.name}" Place without address`);
      if (loc['@type'] === 'VirtualLocation' && !loc.url) errs.push(`${rel}: ${t} "${n.name}" VirtualLocation without url`);
    }
  }
}
if (errs.length) { console.error('✗ JSON-LD CHECK\n  ' + errs.join('\n  ')); process.exit(1); }
console.log(`✓ JSON-LD: ${blocks} blocks parse, ${events} events complete`);
