/* node dev/test/converter.test.js */
'use strict';
const test = require('node:test'), assert = require('node:assert'), zlib = require('zlib');
const C = require('../converter-core.js'), GLB = require('../converter-glb.js');

/* A GIF encoder for test files, written independently of the decoder. */
function lzwEncode(min, idx) {
  const out = [], clear = 1 << min; let bits = 0, n = 0, size = min + 1, next = clear + 2, dict = new Map();
  const put = (c) => { bits |= c << n; n += size; while (n >= 8) { out.push(bits & 255); bits >>>= 8; n -= 8; } };
  put(clear); let cur = idx[0];
  for (let i = 1; i < idx.length; i++) {
    const key = cur * 4096 + idx[i];
    if (dict.has(key)) { cur = dict.get(key); continue; }
    put(cur);
    if (next < 4096) { dict.set(key, next++); if (next - 1 === 1 << size && size < 12) size++; } else { put(clear); dict = new Map(); size = min + 1; next = clear + 2; }
    cur = idx[i];
  }
  put(cur); put(clear + 1); if (n) out.push(bits & 255);
  const b = [min]; for (let i = 0; i < out.length; i += 255) { const s = out.slice(i, i + 255); b.push(s.length, ...s); } return [...b, 0];
}
const w16 = (v) => [v & 255, v >> 8];
function gif(w, h, pal, frames) {
  const bits = Math.max(1, Math.ceil(Math.log2(pal.length))), full = [...pal]; while (full.length < 1 << bits) full.push([0, 0, 0]);
  const b = [...Buffer.from('GIF89a'), ...w16(w), ...w16(h), 0x80 | (bits - 1), 0, 0, ...full.flat(), 0x21, 0xff, 11, ...Buffer.from('NETSCAPE2.0'), 3, 1, 0, 0, 0];
  for (const f of frames) {
    b.push(0x21, 0xf9, 4, ((f.dispose || 0) << 2) | (f.trans === undefined ? 0 : 1), ...w16(f.delay === undefined ? 10 : f.delay), f.trans || 0, 0, 0x2c, ...w16(f.x || 0), ...w16(f.y || 0), ...w16(f.w || w), ...w16(f.h || h), f.interlace ? 0x40 : 0);
    let px = f.px; const fw = f.w || w, fh = f.h || h;
    if (f.interlace) { const rows = []; for (const [s, st] of [[0, 8], [4, 8], [2, 4], [1, 2]]) for (let y = s; y < fh; y += st) rows.push(y); px = rows.flatMap((y) => [...f.px.slice(y * fw, (y + 1) * fw)]); }
    b.push(...lzwEncode(Math.max(2, bits), px));
  }
  return new Uint8Array([...b, 0x3b]);
}
const frames = (g) => [...C.gifFrames(C.parseGif(g))].length && (() => { const o = []; for (const f of C.gifFrames(C.parseGif(g))) o.push(f.slice()); return o; })();
const RGB = [[255, 0, 0], [0, 255, 0], [0, 0, 255], [9, 9, 9]];

test('GIF: large noisy frames survive the full LZW table', () => {
  const pal = Array.from({ length: 256 }, (_, i) => [i, (i * 7) & 255, (i * 13) & 255]); let s = 1; const w = 211, h = 97, px = Array.from({ length: w * h }, () => (s = (s * 16807) % 2147483647) & 255);
  for (const interlace of [false, true]) { const [f] = frames(gif(w, h, pal, [{ px, interlace }])); for (let i = 0; i < px.length; i++) { assert.equal(f[i * 4], pal[px[i]][0]); assert.equal(f[i * 4 + 1], pal[px[i]][1]); assert.equal(f[i * 4 + 3], 255); } }
  const flat = new Array(300 * 300).fill(3); const [f] = frames(gif(300, 300, RGB, [{ px: flat }])); assert.ok(f.every((v, i) => v === (i % 4 === 3 ? 255 : 9)));
});

test('GIF: transparency, offsets and disposal', () => {
  const at = (f, x, y) => [...f.slice((y * 4 + x) * 4, (y * 4 + x) * 4 + 4)], full = (c) => new Array(16).fill(c);
  const f = frames(gif(4, 4, RGB, [{ px: full(0) }, { px: [1, 3, 3, 1], x: 1, y: 1, w: 2, h: 2, trans: 3, dispose: 2 }, { px: [2], x: 0, y: 0, w: 1, h: 1, dispose: 3 }, { px: [1], x: 3, y: 3, w: 1, h: 1 }]));
  assert.deepEqual(at(f[1], 1, 1), [0, 255, 0, 255]); assert.deepEqual(at(f[1], 2, 1), [255, 0, 0, 255]); assert.deepEqual(at(f[2], 1, 1), [0, 0, 0, 0]); assert.deepEqual(at(f[2], 0, 0), [0, 0, 255, 255]); assert.deepEqual(at(f[3], 0, 0), [255, 0, 0, 255]); assert.deepEqual(at(f[3], 3, 3), [0, 255, 0, 255]);
});

test('GIF: damaged files never hang or crash', () => {
  const good = gif(40, 30, RGB, [{ px: Array.from({ length: 1200 }, (_, i) => i % 3) }, { px: new Array(1200).fill(1) }]); let s = 7; const rnd = () => (s = (s * 16807) % 2147483647);
  for (let i = 0; i < 3000; i++) { const b = good.slice(0, i % 3 ? good.length : rnd() % good.length); for (let k = 0; k < 4 && b.length > 13; k++) b[6 + (rnd() % (b.length - 6))] = rnd() & 255; try { const g = C.parseGif(b); if (g.w * g.h < 1e5) for (const f of C.gifFrames(g)) assert.equal(f.length, g.w * g.h * 4); } catch (e) { assert.match(e.message, /^(not-a-gif|bad-size|no-frames|too-many-frames)$/); } }
});

test('delays: 0 and 10 ms mean 100 ms; sampling keeps the length', () => {
  assert.deepEqual(C.parseGif(gif(4, 4, RGB, [0, 1, 2, 5].map((delay) => ({ px: new Array(16).fill(0), delay })))).delays, [100, 100, 20, 50]);
  for (const d of [new Array(300).fill(20), [500, 20, 20, 20, 900], [40], new Array(33).fill(33)]) for (const fps of [12, 25, 30]) { const p = C.sample(d, fps); assert.ok(Math.abs(p.reduce((a, x) => a + x.d, 0) - d.reduce((a, b) => a + b)) < 1e-6); assert.ok(p.every((x, i) => !i || x.i > p[i - 1].i)); }
});

test('plans always fit', () => {
  for (const [w, h] of [[498, 280], [100, 1000], [4096, 16], [1, 1], [640, 640], [33, 7]]) for (const n of [1, 2, 60, 400, 3000]) for (const side of [128, 256, 512]) for (const sheet of [1024, 2048, 4096]) {
    const p = C.plan(w, h, new Array(n).fill(40), { side, sheet, fps: 25 }), rows = Math.ceil(p.picks.length / p.cols); assert.ok(p.cols * p.cw <= p.W && rows * p.ch <= p.H && p.W <= sheet && p.H <= sheet && p.cw % 4 === 0 && p.ch % 4 === 0 && Math.log2(p.W) % 1 === 0 && Math.log2(p.H) % 1 === 0, `${w}x${h} ${n}`);
  }
  assert.throws(() => { C.fitSheet(1, 5000, 5000, 1024).W; });
});

test('BLP and TGA: layout and picture quality', () => {
  const W = 256, H = 128, px = new Uint8ClampedArray(W * H * 4); for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) px.set([x, y * 2, 255 - x, Math.min(255, y * 3)], (y * W + x) * 4);
  for (const opaque of [false, true]) {
    const b = C.encodeBlp(px, W, H, opaque), v = new DataView(b.buffer); assert.equal(b.length, 1172 + (W * H) / (opaque ? 2 : 1)); assert.deepEqual([Buffer.from(b.slice(0, 4)).toString(), v.getUint32(4, true), b[8], b[9], b[10], v.getUint32(12, true), v.getUint32(16, true), v.getUint32(20, true), v.getUint32(84, true)], ['BLP2', 1, 2, opaque ? 0 : 8, opaque ? 0 : 7, W, H, 1172, b.length - 1172]);
    const d = C.decodeBlp(b).px; let e = 0, a = 0; for (let i = 0; i < px.length; i += 4) { if (px[i + 3] || opaque) for (let k = 0; k < 3; k++) e += (px[i + k] - d[i + k]) ** 2; if (!opaque) a = Math.max(a, Math.abs(px[i + 3] - d[i + 3])); } const psnr = 10 * Math.log10(255 ** 2 / (e / (W * H * 3))); assert.ok(psnr > 36, 'PSNR ' + psnr); assert.ok(a <= 3, 'alpha error ' + a);
  }
  const t = C.encodeTga(px, W, H); assert.equal(t.length, 18 + W * H * 4); assert.deepEqual([...t.slice(18, 22)], [255, 254, 0, 255]);
});

test('sheet: frames land in their cells, edges are bled', () => {
  const g = C.parseGif(gif(8, 8, RGB, [0, 1, 2].map((c) => ({ px: Array.from({ length: 64 }, (_, i) => (i % 8 < 4 ? c : 3)), trans: 3, dispose: 2 })))), pl = C.plan(8, 8, g.delays, { side: 8, sheet: 64 }), s = C.buildSheet(C.gifFrames(g), 8, 8, pl); assert.equal(s.opaque, false);
  for (let i = 0; i < 3; i++) { const o = (i % pl.cols) * 8 * 4, want = RGB[i]; assert.deepEqual([...s.px.slice(o, o + 4)], [...want, 255]); assert.equal(s.px[o + 19], 0); assert.deepEqual([...s.px.slice(o + 16, o + 19)], want); }
});

test('ZIP is readable by an independent reader', () => {
  const files = [{ name: 'a/ü.txt', data: Buffer.from('hello '.repeat(99)) }, { name: 'b', data: new Uint8Array(0) }];
  for (const def of [undefined, (d) => zlib.deflateRawSync(d)]) { const z = Buffer.from(C.zip(files, def)); let p = 0; for (const f of files) { assert.equal(z.readUInt32LE(p), 0x04034b50); const m = z.readUInt16LE(p + 8), cs = z.readUInt32LE(p + 18), nl = z.readUInt16LE(p + 26); assert.equal(z.slice(p + 30, p + 30 + nl).toString(), f.name); const body = z.slice(p + 30 + nl, p + 30 + nl + cs), data = m ? zlib.inflateRawSync(body) : body; assert.ok(data.equals(Buffer.from(f.data))); assert.equal(z.readUInt32LE(p + 14), zlib.crc32(f.data)); p += 30 + nl + cs; } }
});

test('names, ids, links and manifests cannot smuggle anything in', () => {
  assert.equal(C.cleanName('a|cffff0000b\n\u0000'), 'a cffff0000b'); assert.equal(C.cleanName('  '), 'GIF'); assert.equal(C.makeId('../Ünï cöde!', new Set(['uni_code'])), 'uni_code_2'); assert.equal(C.makeId('猫', new Set()), 'gif');
  const ok = { id: 'a', name: 'A', file: 'a.blp', w: 8, h: 8, sw: 64, sh: 64, cols: 8, d: [100] };
  for (const bad of [{ file: '../a.blp' }, { file: 'a.exe' }, { id: 'a"' }, { w: '8' }, { d: [] }, { d: ['1 } os'] }, { cols: 0 }]) assert.equal(C.readManifest(JSON.stringify({ gifs: [{ ...ok, ...bad }] })).gifs.length, 0, JSON.stringify(bad)); assert.equal(C.readManifest(JSON.stringify({ gifs: [ok, ok] })).gifs.length, 1); for (const t of ['', 'null', '[]', '{"gifs":5}']) assert.equal(C.readManifest(t).gifs.length, 0);
  const R = C.resolveUrl; assert.equal(R('javascript:alert(1)'), null); assert.equal(R('file:///c:/x.gif'), null); assert.equal(R('https://user:pw@x.com/a.gif'), null); assert.equal(R('nope'), null); assert.equal(R('http://x.com/a.gif'), 'https://x.com/a.gif');
  assert.equal(R('https://giphy.com/gifs/cat-funny-l0MYt5jPR6QX5pnqM'), 'https://media.giphy.com/media/l0MYt5jPR6QX5pnqM/giphy.gif'); assert.equal(R('https://media2.giphy.com/media/v1.Y2lkPTc5/l0MYt5jPR6QX5pnqM/200w.webp?cid=1'), 'https://media.giphy.com/media/l0MYt5jPR6QX5pnqM/giphy.gif'); assert.equal(R('https://i.giphy.com/l0MYt5jPR6QX5pnqM.gif'), 'https://i.giphy.com/l0MYt5jPR6QX5pnqM.gif'); assert.equal(R('https://i.imgur.com/abcdefg.gifv'), 'https://i.imgur.com/abcdefg.gif'); assert.equal(C.nameFromUrl('https://media.tenor.com/abc/happy-cat.gif'), 'happy cat');
});
test('converter link: only the own page in an AddOns folder', () => {
  const ok = 'file:///C:/Games/World%20of%20Warcraft/_forever_/Interface/AddOns/XPAtelier/Converter/XPAtelier-Converter.html'; assert.ok(C.isConverterLink(ok)); for (const bad of [ok.replace('file:', 'https:'), ok + '"', ok.replace('/AddOns', ''), 5]) assert.ok(!C.isConverterLink(bad));
  const f = C.libraryFiles({ converter: ok, gifs: [{ id: 'a', name: 'Ä"', file: 'a.blp', w: 8, h: 8, sw: 64, sh: 64, cols: 8, d: [100, 100] }] }).map((x) => Buffer.from(x.data).toString()); assert.match(f[0], /Interface: 16001/); assert.match(f[1], /^XPAtelierLibrary = \{$/m); assert.match(f[1], /name = "Ä\\034", file = "a.blp"/);
});

/* A box as GLB: moved by its node, with indices, one coloured material */
function glb(change = () => {}) {
  const pos = [], idx = []; for (let i = 0; i < 8; i++) pos.push(i & 1, i & 2 ? 2 : 0, i & 4 ? 1 : 0); for (const q of [[0, 2, 3, 1], [4, 5, 7, 6], [0, 1, 5, 4], [2, 6, 7, 3], [0, 4, 6, 2], [1, 3, 7, 5]]) idx.push(q[0], q[1], q[2], q[0], q[2], q[3]);
  const bin = Buffer.concat([Buffer.from(new Float32Array(pos).buffer), Buffer.from(new Uint16Array(idx).buffer)]);
  const j = { asset: { version: '2.0' }, scene: 0, scenes: [{ nodes: [0] }], nodes: [{ translation: [5, 1, 0], scale: [2, 2, 2], children: [1] }, { mesh: 0 }], meshes: [{ primitives: [{ attributes: { POSITION: 0 }, indices: 1, material: 0 }] }], materials: [{ pbrMetallicRoughness: { baseColorFactor: [1, 0.5, 0, 1] } }], accessors: [{ bufferView: 0, componentType: 5126, count: 8, type: 'VEC3' }, { bufferView: 1, componentType: 5123, count: 36, type: 'SCALAR' }], bufferViews: [{ buffer: 0, byteOffset: 0, byteLength: 96 }, { buffer: 0, byteOffset: 96, byteLength: 72 }], buffers: [{ byteLength: bin.length }] };
  change(j); let s = Buffer.from(JSON.stringify(j)); s = Buffer.concat([s, Buffer.alloc((4 - (s.length % 4)) % 4, 32)]); const u = (...v) => Buffer.from(new Uint32Array(v).buffer);
  return new Uint8Array(Buffer.concat([u(0x46546c67, 2, 28 + s.length + bin.length, s.length, 0x4e4f534a), s, u(bin.length, 0x004e4942), bin]));
}
test('3D models: moved by their nodes, centred, damaged files do not crash', () => {
  const m = GLB.read(glb()); assert.equal(m.parts.length, 1); assert.equal(m.parts[0].pos.length, 36 * 3); assert.deepEqual([m.low, m.high], [1, 5]); assert.ok(Math.abs(m.radius - Math.SQRT2) < 1e-5); assert.deepEqual(m.parts[0].factor, [1, 0.5, 0, 1]); assert.ok(m.parts[0].normal.some((v) => v !== 0));
  const s = GLB.read(glb((j) => { j.nodes = [{ mesh: 0, skin: 0 }, { translation: [0, 3, 0] }]; j.scenes[0].nodes = [0, 1]; j.skins = [{ joints: [1] }]; })); assert.deepEqual([s.low, s.high], [0, 2], 'no weights: the node counts');
  assert.throws(() => GLB.read(glb((j) => { j.extensionsRequired = ['KHR_draco_mesh_compression']; })), /packed/); for (const f of [(j) => { j.meshes[0].primitives = []; }, (j) => { delete j.accessors; }, (j) => { j.bufferViews[1].byteLength = 1e9; j.accessors[1].count = 2e6; }]) assert.throws(() => GLB.read(glb(f)));
  assert.throws(() => GLB.read(new Uint8Array(30)), /type/);
});
module.exports = { gif, glb };
if (process.argv[2] === '--sample') { const W = 160, H = 90, fr = []; for (let k = 0; k < 24; k++) fr.push({ delay: 5, trans: 0, dispose: 2, px: Array.from({ length: W * H }, (_, i) => { const x = i % W, y = (i / W) | 0, d = Math.hypot(x - 20 - k * 5, y - 45 - 25 * Math.sin(k / 3.8)); return d < 14 ? 1 : d < 18 ? 2 : 0; }) }); require('fs').writeFileSync(process.argv[3] + '/sample.glb', glb()); require('fs').writeFileSync(process.argv[3] + '/sample.gif', gif(W, H, [[0, 0, 0], [255, 210, 63], [240, 60, 90], [0, 0, 0]], fr)); }
