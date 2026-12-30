/* Draws the pictures of the project page into docs/. Needs Microsoft Edge.
 * node dev/pictures.js [folder with GifStrike's Media/Builtin.lua: its drawings serve as "own pictures"] */
'use strict';
const fs = require('fs'), path = require('path'), os = require('os'), zlib = require('zlib');
const { client, bytes } = require('./test/wow.js'), paint = require('./test/paint.js');
const out = path.join(__dirname, '..', 'docs'), tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'xpatelier-')); fs.mkdirSync(out, { recursive: true });
const up = () => { const w = client({ locale: 'enUS' }); w.xp = { level: 40, xp: 52000, max: 90700, rested: 16000, cap: 60 }; w.quests = [{ questID: 1, xp: 14500, done: true }]; w.run2 = (c) => w.lua(bytes('local _, ns = ... ' + c)); return w; };
const begin = (w) => { w.start(); w.wait(2); w.run2('ns.char.session.start = GetServerTime() - 20520 ns.char.session.gained = 83220'); w.wait(2); };
const move = (o, dx, dy) => { const m = (r) => [r[0] + dx, r[1] + dy, r[2], r[3]]; return { ...o, r: m(o.r), clip: o.clip && m(o.clip), masks: o.masks && o.masks.map((k) => ({ ...k, r: m(k.r) })) }; };

/* ---- Animated picture ---- */
function readPng(file) {
  const b = fs.readFileSync(file), idat = []; let p = 8, w, h, n;
  while (p < b.length) { const len = b.readUInt32BE(p), t = b.toString('latin1', p + 4, p + 8), d = b.subarray(p + 8, p + 8 + len); if (t === 'IHDR') { w = d.readUInt32BE(0); h = d.readUInt32BE(4); n = d[9] === 6 ? 4 : 3; } else if (t === 'IDAT') idat.push(d); p += 12 + len; }
  const raw = zlib.inflateSync(Buffer.concat(idat)), s = w * n, px = new Uint8Array(h * s);
  for (let y = 0; y < h; y++) { const f = raw[y * (s + 1)]; for (let x = 0; x < s; x++) { const a = x >= n ? px[y * s + x - n] : 0, u = y ? px[(y - 1) * s + x] : 0, c = y && x >= n ? px[(y - 1) * s + x - n] : 0, q = a + u - c, A = Math.abs(q - a), B = Math.abs(q - u), C = Math.abs(q - c); px[y * s + x] = raw[y * (s + 1) + 1 + x] + [0, a, u, (a + u) >> 1, A <= B && A <= C ? a : B <= C ? u : c][f]; } }
  return { w, h, n, px };
}
function lzw(idx) {
  const o = []; let bits = 0, n = 0, size = 9, next = 258, dict = new Map(); const put = (c) => { bits |= c << n; n += size; while (n >= 8) { o.push(bits & 255); bits >>>= 8; n -= 8; } };
  put(256); let cur = idx[0];
  for (let i = 1; i < idx.length; i++) { const key = cur * 256 + idx[i], hit = dict.get(key); if (hit !== undefined) { cur = hit; continue; } put(cur); if (next < 4096) { dict.set(key, next++); if (next - 1 === 1 << size && size < 12) size++; } else { put(256); dict = new Map(); size = 9; next = 258; } cur = idx[i]; }
  put(cur); put(257); if (n) o.push(bits & 255);
  const parts = [Buffer.from([8])]; for (let i = 0; i < o.length; i += 255) { const s = o.slice(i, i + 255); parts.push(Buffer.from([s.length, ...s])); } parts.push(Buffer.from([0])); return Buffer.concat(parts);
}
/* 255 shared colours, colour 255 means "as before" */
function writeGif(file, frames, delay) {
  const { w, h, n } = frames[0], count = new Map(); for (const f of frames) for (let i = 0; i < f.px.length; i += n) { const k = ((f.px[i] >> 2) << 12) | ((f.px[i + 1] >> 2) << 6) | (f.px[i + 2] >> 2); count.set(k, (count.get(k) || 0) + 1); }
  const make = (list) => { const lo = [63, 63, 63], hi = [0, 0, 0]; let sum = 0; for (const [c, q] of list) { sum += q; for (let i = 0; i < 3; i++) { lo[i] = Math.min(lo[i], c[i]); hi[i] = Math.max(hi[i], c[i]); } } const wide = hi.map((v, i) => v - lo[i]), axis = wide.indexOf(Math.max(...wide)); return { list, axis, score: wide[axis] ** 1.6 * Math.sqrt(sum) }; };
  const boxes = [make([...count].map(([k, q]) => [[k >> 12, (k >> 6) & 63, k & 63], q]))];
  while (boxes.length < 255) { let at = 0; boxes.forEach((b, i) => { if (b.score > boxes[at].score) at = i; }); const b = boxes[at]; if (b.score <= 0 || b.list.length < 2) break; b.list.sort((x, y) => x[0][b.axis] - y[0][b.axis]); const half = b.list.reduce((a, e) => a + Math.sqrt(e[1]), 0) / 2; let s = 0, i = 0; while (i < b.list.length - 1 && s < half) s += Math.sqrt(b.list[i++][1]); i = Math.max(1, i); boxes.splice(at, 1, make(b.list.slice(0, i)), make(b.list.slice(i))); }
  const pal = boxes.map((b) => { let s = 0; const c = [0, 0, 0]; for (const [v, q] of b.list) { s += q; for (let i = 0; i < 3; i++) c[i] += (v[i] * 4 + 2) * q; } return c.map((v) => Math.round(v / s)); }), near = new Map();
  const find = (r, g, b) => { const k = ((r >> 2) << 12) | ((g >> 2) << 6) | (b >> 2); let v = near.get(k); if (v === undefined) { let best = 1e9; pal.forEach((c, i) => { const d = (c[0] - r) ** 2 * 0.9 + (c[1] - g) ** 2 * 1.6 + (c[2] - b) ** 2 * 0.6; if (d < best) { best = d; v = i; } }); near.set(k, v); } return v; };
  const u = (v) => [v & 255, v >> 8], flat = pal.flat(); while (flat.length < 768) flat.push(0);
  const parts = [Buffer.from([...Buffer.from('GIF89a'), ...u(w), ...u(h), 0xf7, 0, 0, ...flat, 0x21, 0xff, 11, ...Buffer.from('NETSCAPE2.0'), 3, 1, 0, 0, 0])]; let old;
  for (const f of frames) { const idx = new Uint8Array(w * h), now = new Uint8Array(w * h); for (let i = 0, o = 0; i < idx.length; i++, o += n) { now[i] = find(f.px[o], f.px[o + 1], f.px[o + 2]); idx[i] = old && old[i] === now[i] ? 255 : now[i]; } old = now; parts.push(Buffer.from([0x21, 0xf9, 4, 0x05, ...u(delay), 255, 0, 0x2c, 0, 0, 0, 0, ...u(w), ...u(h), 0]), lzw(idx)); }
  parts.push(Buffer.from([0x3b])); fs.writeFileSync(file, Buffer.concat(parts));
}

async function animation() {
  const w = up(), F = 54, dt = 1 / 15, bars = [4, 29, 20, 23, 18]; begin(w); w.run2('ns.bar:Hide() DEMO = {}');
  bars.forEach((t, i) => w.run2(`local b = ns.CreateBar(UIParent) b:SetPoint("TOP", 0, ${-46 - i * 100}) DEMO[${i + 1}] = b b.look = ns.Design:Clean(ns.Design:Themed(ns.THEMES[${t}], ns.Design:Clean({ width = 660 }))) b:Apply(b.look) b.d = {} for k, v in pairs(ns.DEMO) do b.d[k] = v end b.d.xp = ${[52000, 83500, 30000, 61000, 44000][i]} b.d.left = b.d.max - b.d.xp b:SetData(b.d, true)`));
  w.wait(3); const shots = [];
  for (let f = 0; f < F; f++) {
    if (f === 6 || f === 28) w.run2(`for i, b in ipairs(DEMO) do if i % 2 == ${f === 6 ? 1 : 0} and i ~= 2 then b.d.xp = b.d.xp + 7400 b.d.left = b.d.max - b.d.xp b:SetData(b.d) b:Gain(7400) end end`);
    if (f === 16) w.run2('local b = DEMO[2] b.d.level = 41 b.d.xp = 9000 b.d.left = b.d.max - 9000 b:SetData(b.d, false, true) b:Gain(16200) b:Burst()');
    for (let i = 0; i < 4; i++) w.tick(dt / 4);
    shots.push({ file: path.join(tmp, 'f' + f + '.png'), ops: w.scene(), x: 243, y: 0, w: 880, h: 520, back: ['#16131f', '#16131f'] });
  }
  for (const s of shots) s.ops = s.ops.filter((o) => o.r[0] < 1130); // without the minimap button
  await paint(shots); writeGif(path.join(out, 'bars.gif'), shots.map((s) => readPng(s.file)), 7);
}

/* ---- Pages of the studio ---- */
const css = 'body{background:radial-gradient(1000px 600px at 1500px 80px,#2b2150,#0e0c16);width:1920px;height:1080px;color:#f1eefb;font-family:"Segoe UI",sans-serif}h1{position:absolute;left:90px;top:40px;margin:0;font-size:60px;font-weight:700}h2{position:absolute;left:92px;top:120px;margin:0;font-size:29px;font-weight:400;color:#b7addb}small{position:absolute;right:30px;bottom:16px;color:#8d84ad;font-size:18px}canvas{position:absolute}';
const page = (h1, h2, left, top) => `<style>${css}canvas{left:${left}px;top:${top}px;border-radius:14px}</style><h1>${h1}</h1><h2>${h2}</h2>{{canvas}}<small>Rendered preview, not an in-game screenshot</small>`;
function stills(media) {
  const w = up(), lua = w.run2, shots = [];
  if (media) { const text = fs.readFileSync(path.join(media, 'Builtin.lua'), 'utf8'); w.lua('local _, ns = "", {} ' + bytes(text.replace(/^local _, ns = \.\.\.$/m, '')) + '\nXPAtelierLibrary = { gifs = ns.BuiltinGifs }'); process.env.ADDONS = tmp; fs.cpSync(path.join(media, 'gifs'), path.join(tmp, 'XPAtelier_Library'), { recursive: true }); }
  begin(w); lua('ns.Place(0, 0) ns.Design:Set("width", 640)');
  const all = []; for (let i = 1; i <= 32; i++) { lua(`ns.Design:UseTheme(ns.THEMES[${i}])`); w.wait(1.6 + i * 0.13); for (const o of w.scene(lua('return ns.bar')[0])) all.push(move(o, 430 + ((i - 1) % 3) * 840 - 683, 62 + Math.floor((i - 1) / 3) * 112 - 384)); }
  shots.push({ file: path.join(out, 'looks.png'), ops: all, x: 0, y: 0, w: 2540, h: 1236, scale: 0.67, back: ['#1a1628', '#141020'], page: [1920, 1080], html: page('One experience bar, your own look', '32 ready-made themes, and every part of them can be changed', 110, 188) });
  lua('ns.Design:Set("width", 720) ns.Place(0, -900)');
  const studio = (n, id, theme, h1, h2, more = '', scroll = 0) => { lua(`ns.Design:UseTheme(ns.THEMES[${theme}]) ${more} ns.UI.Open("${id}")`); w.wait(2.2); while (Math.abs((w.now % 1.25) - 0.55) > 0.03) w.tick(0.02); /* the drawings of GifStrike are fully visible then */ if (scroll) w.each(w.G.get('XPAtelierWindow'), (f) => { if (f.kind === 'ScrollFrame' && w.visible(f)) f.scroll = scroll; }); shots.push({ file: path.join(out, n + '.png'), ops: w.scene(w.G.get('XPAtelierWindow')), x: 213, y: 14, w: 940, h: 680, scale: 1.22, back: ['#0e0d15'], page: [1920, 1080], html: page(h1, h2, 387, 190) }); };
  studio('studio', 'themes', 4, 'Pick a look by its picture', 'The preview on top shows every change at once');
  studio('materials', 'material', 17, 'From glass to dragon scales', '25 materials, 5 shapes, border, shadow and glow');
  studio('animations', 'motion', 27, 'Bring it to life', 'Running lights, sparks, 15 kinds of particles and fireworks at a new level');
  studio('texts', 'text', 5, 'Your numbers, where you want them', 'Switch every piece of information on or off');
  if (media) studio('own', 'own', 10, 'Your own pictures and GIFs', 'As a figure, running along, or as the filling of the bar', 'local g = ns.Own.list ns.Design:Apply({ figL = g[5].key, figR = g[9].key })', 182);
  return paint(shots);
}
(async () => { await stills(process.argv[2]); await animation(); for (const f of fs.readdirSync(out)) console.log(f, Math.round(fs.statSync(path.join(out, f)).size / 1024) + ' KB'); })();
