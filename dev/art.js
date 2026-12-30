/* Draws every picture of the add-on from maths. No third-party artwork is used.
 * node dev/art.js [folder for a preview] */
'use strict';
const fs = require('fs'), path = require('path');
const { encodeTga, png } = require('./util.js');
const OUT = path.join(__dirname, '..', 'XPAtelier', 'Media');
const { sin, cos, abs, min, max, hypot, PI, atan2, floor, sqrt, exp } = Math;
const cl = (v, a = 0, b = 1) => (v < a ? a : v > b ? b : v), mix = (a, b, t) => a + (b - a) * t;
const smooth = (a, b, x) => { const t = cl((x - a) / (b - a)); return t * t * (3 - 2 * t); };
const rot = (x, y, a) => [x * cos(a) - y * sin(a), x * sin(a) + y * cos(a)];
const box = (x, y, w, h, r = 0) => { const a = abs(x) - w + r, b = abs(y) - h + r; return hypot(max(a, 0), max(b, 0)) + min(max(a, b), 0) - r; };
const seg = (x, y, ax, ay, bx, by, r) => { const px = x - ax, py = y - ay, qx = bx - ax, qy = by - ay, h = cl((px * qx + py * qy) / (qx * qx + qy * qy)); return hypot(px - qx * h, py - qy * h) - r; };
const poly = (x, y, v) => {
  let d = 1e9, s = 1;
  for (let i = 0, j = v.length - 1; i < v.length; j = i++) {
    const ex = v[j][0] - v[i][0], ey = v[j][1] - v[i][1], wx = x - v[i][0], wy = y - v[i][1], t = cl((wx * ex + wy * ey) / (ex * ex + ey * ey));
    d = min(d, (wx - ex * t) ** 2 + (wy - ey * t) ** 2);
    const a = y >= v[i][1], b = y < v[j][1], c = ex * wy > ey * wx; if ((a && b && c) || (!a && !b && !c)) s = -s;
  }
  return s * sqrt(d);
};
const ell = (x, y, a, b = a) => (hypot(x / a, y / b) - 1) * min(a, b);
const star = (x, y, n, R, r) => { const v = []; for (let i = 0; i < n * 2; i++) { const a = (i * PI) / n - PI / 2, q = i % 2 ? r : R; v.push([cos(a) * q, sin(a) * q]); } return poly(x, y, v); };
const heart = (x, y) => { x = abs(x); y = -y + 0.42; if (y + x > 1) return hypot(x - 0.25, y - 0.75) - 0.3536; return sqrt(min(x * x + (y - 1) ** 2, (x - 0.5 * max(x + y, 0)) ** 2 + (y - 0.5 * max(x + y, 0)) ** 2)) * Math.sign(x - y); };

/* f(x, y) in pixels -> [r, g, b, a] or a (white) or undefined */
const W3 = [255, 255, 255];
function tex(w, h, f, n = 4) {
  const px = new Uint8ClampedArray(w * h * 4);
  for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
    let r = 0, g = 0, b = 0, a = 0;
    for (let q = 0; q < n * n; q++) { const v = f(i + (q % n + 0.5) / n, j + (floor(q / n) + 0.5) / n), c = typeof v === 'number' ? [255, 255, 255, v] : v; const k = cl(c[3]); r += c[0] * k; g += c[1] * k; b += c[2] * k; a += k; }
    const o = (j * w + i) * 4; if (a) { px[o] = r / a; px[o + 1] = g / a; px[o + 2] = b / a; } else px[o] = px[o + 1] = px[o + 2] = 255; px[o + 3] = (a / (n * n)) * 255;
  }
  return { px, w, h };
}
const save = (name, t) => { const f = path.join(OUT, name + '.tga'); fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, encodeTga(t.px, t.w, t.h)); return t; };
const mirror = (t) => { const px = new Uint8ClampedArray(t.px.length); for (let y = 0; y < t.h; y++) for (let x = 0; x < t.w; x++) for (let c = 0; c < 4; c++) px[(y * t.w + x) * 4 + c] = t.px[(y * t.w + t.w - 1 - x) * 4 + c]; return { ...t, px }; };

/* ---- bar ends. Heights are 1, the end is `cap` wide. inside(x, y) for the left end ---- */
const SHAPES = {
  round: (x, y, c) => { const v = min(y, 1 - y); return x >= c || v >= c || hypot(c - x, c - v) <= c; },
  cut: (x, y, c) => { const v = min(y, 1 - y); return x + v >= c; },
  scoop: (x, y, c) => { const v = min(y, 1 - y); return hypot(x, v) >= c; },
  point: (x, y, c) => x >= c * abs(1 - 2 * y),
};
const STEPS = 10, PADDING = 1 / 14; // PADDING is repeated in Core/Shape.lua
for (const s in SHAPES) for (let k = 1; k <= STEPS; k++) {
  const cap = k / STEPS / 2, inside = SHAPES[s];
  const m = tex(32, 64, (i, j) => (inside((i / 32) * cap, j / 64, cap) ? 1 : 0), 8);
  save(`shape/${s}${k}-l`, m); save(`shape/${s}${k}-r`, mirror(m));
  const o = tex(32, 64, (i, j) => { const x = (i / 32) * (cap + PADDING) - PADDING, y = (j / 64) * (1 + 2 * PADDING) - PADDING; return x >= 0 && y >= 0 && y <= 1 && inside(x, y, cap) ? 0 : 1; }, 8);
  save(`shape/${s}${k}-ol`, o); save(`shape/${s}${k}-or`, mirror(o));
}
save('white', tex(8, 8, () => 1, 1));

/* ---- fills: grey, tinted in game, repeating to the side ---- */
const hash = (x, y, s = 0) => { let h = Math.imul(x, 374761393) + Math.imul(y, 668265263) + Math.imul(s, 982451653); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
const noise = (x, y, px, s) => { const i = floor(x), j = floor(y), u = smooth(0, 1, x - i), v = smooth(0, 1, y - j), m = (n) => ((n % px) + px) % px; return mix(mix(hash(m(i), j, s), hash(m(i + 1), j, s), u), mix(hash(m(i), j + 1, s), hash(m(i + 1), j + 1, s), u), v); };
const fbm = (x, y, p, s) => { let a = 0.5, r = 0; for (let o = 0; o < 4; o++) { r += a * noise(x, y, p, s + o); x *= 2; y *= 2; p *= 2; a /= 2; } return r / 0.9375; };
const shade = (v) => 1 - 0.28 * v * v; // a little darker at the bottom
const FILLS = {
  smooth: (u, v) => mix(1, 0.7, v),
  gloss: (u, v) => (v < 0.48 ? mix(1, 0.88, v / 0.48) : mix(0.66, 0.86, (v - 0.48) / 0.52)),
  glass: (u, v) => 0.62 + 0.38 * exp(-(((v - 0.2) / 0.13) ** 2)) + 0.16 * smooth(0.6, 1, v),
  satin: (u, v) => 0.6 + 0.4 * sin(PI * v) ** 1.2,
  metal: (u, v) => (0.64 + 0.36 * sin(PI * cl(v * 1.05)) ** 0.8) * (0.86 + 0.14 * noise(u * 6, v * 64, 6, 3)) * (0.9 + 0.1 * noise(u * 40, v * 64, 40, 9)),
  liquid: (u, v) => { const a = sin(2 * PI * (u * 2 + 0.18 * sin(2 * PI * u) + v * 0.35)), b = sin(2 * PI * (u * 3 - v * 0.8 + 0.1 * sin(2 * PI * (u * 2 + v)))); return (0.76 + 0.12 * a + 0.12 * b) * shade(v); },
  stripes: (u, v) => mix(0.7, 1, smooth(0.46, 0.5, abs(((u * 8 + v * 2) % 1) - 0.5) + 0.23)) * shade(v),
  carbon: (u, v) => { const x = u * 32, y = v * 8, c = (floor(x) + floor(y)) % 2, f = c ? x % 1 : y % 1; return (0.55 + 0.4 * sin(PI * f)) * (c ? 1 : 0.82) * shade(v); },
  crystal: (u, v) => { let a = 9, b = 9, id = 0; const x = u * 12, y = v * 3; for (let j = -1; j < 5; j++) for (let i = floor(x) - 1; i <= floor(x) + 1; i++) { const m = ((i % 12) + 12) % 12, d = hypot(x - i - hash(m, j, 1), y - j - hash(m, j, 2)); if (d < a) { b = a; a = d; id = hash(m, j, 5); } else if (d < b) b = d; } return min(1, 0.6 + 0.34 * id + 0.35 * (1 - smooth(0, 0.09, b - a))); },
  scales: (u, v) => { let r = 0.5; for (let n = 5; n >= 0; n--) { const cy = n * 0.25 - 0.1, x = ((u * 16 + (n % 2 ? 0.5 : 0) + 100) % 1) - 0.5, d = hypot(x, (v - cy) * 4 * 0.55); if (d < 0.6 && v >= cy - 0.12) { r = mix(1, 0.52, smooth(0.1, 0.6, d)); } } return r; },
  stars: (u, v) => { let r = 0.5 + 0.2 * fbm(u * 8, v * 2, 8, 7); for (let n = 0; n < 40; n++) { let x = abs(u - hash(n, 1, 4)); x = min(x, 1 - x) * 256; const y = abs(v - hash(n, 2, 4)) * 64, s = 0.6 + 1.6 * hash(n, 3, 4); r += exp(-hypot(x, y) / s) + 0.35 * exp(-(x * 3 + y / 2) / s) + 0.35 * exp(-(y * 3 + x / 2) / s); } return min(1, r); },
  plasma: (u, v) => { const n = fbm(u * 8, v * 2.4, 8, 21), m = fbm(u * 6, v * 3, 6, 40); return min(1, 0.52 + 0.55 * (1 - smooth(0, 0.09, abs(n - 0.5))) + 0.3 * (1 - smooth(0, 0.05, abs(m - 0.47)))); },
  clouds: (u, v) => 0.58 + 0.42 * smooth(0.25, 0.75, fbm(u * 8, v * 2.5, 8, 11)),
  pixel: (u, v) => (0.68 + 0.32 * hash(floor(u * 32), floor(v * 8), 6)) * mix(1, 0.86, v),
};
for (const k in FILLS) save('fill/' + k, tex(256, 64, (i, j) => { const v = cl(FILLS[k](i / 256, j / 64)) * 255; return [v, v, v, 1]; }, 2));

/* ---- effects ---- */
// Glow and shadow: nine pieces, the middle starts at 32. One picture per corner radius, see RADII in UI/Bar.lua.
[0.1, 0.35, 0.55, 0.75, 0.88].forEach((q, n) => {
  const R = q * 32, rim = 32 - R, d = (i, j) => hypot(i - 32, j - 32) - R;
  save('fx/shadow' + (n + 1), tex(64, 64, (i, j) => (1 - smooth(0, rim - 1, d(i, j))) ** 1.6, 2));
  save('fx/glow' + (n + 1), tex(64, 64, (i, j) => { const v = d(i, j); return v < 0 ? exp((v / rim) * 9) : (1 - smooth(0, rim - 1, v)) ** 2.2; }, 2));
});
save('fx/spark', tex(32, 64, (i, j) => { const x = abs(i - 16) / 16, y = abs(j - 32) / 32; return cl(exp(-x * 9) * 0.9 + exp(-hypot(x, y * 1.4) * 5) * 0.8) * (1 - smooth(0.75, 1, x)); }, 1));
save('fx/shine', tex(64, 16, (i) => sin((PI * i) / 64) ** 3, 1));
save('fx/sheen', tex(8, 64, (i, j) => { const v = j / 64; return v < 0.5 ? mix(0.95, 0.3, v * 2) * smooth(0, 0.05, v) : 0; }, 2));
const fx = (n, f) => save('fx/' + n, tex(32, 32, (i, j) => f((i - 16) / 16, (j - 16) / 16), 4));
fx('bubble', (x, y) => { const d = hypot(x, y); return cl((d < 0.8 ? 0.16 + 0.75 * smooth(0.5, 0.78, d) : 0) + (hypot(x + 0.32, y + 0.34) < 0.17 ? 0.9 : 0)); });
fx('dot', (x, y) => (1 - smooth(0, 0.95, hypot(x, y))) ** 1.6);
fx('spark4', (x, y) => cl(exp(-(abs(x) * 14 + abs(y) * 2.6)) + exp(-(abs(y) * 14 + abs(x) * 2.6)) + exp(-hypot(x, y) * 7)) * (1 - smooth(0.8, 1, max(abs(x), abs(y)))));
fx('star', (x, y) => (star(x, y - 0.05, 5, 0.9, 0.4) < 0 ? 1 : 0));
fx('heart', (x, y) => (heart(x / 1.5, y / 1.5) < 0 ? 1 : 0));
fx('snow', (x, y) => { const a = atan2(y, x), r = hypot(x, y), k = ((a / (PI / 3) + 60.5) % 1 - 0.5) * (PI / 3), u = r * cos(k), v = abs(r * sin(k)); return (u < 0.88 && v < 0.07) || seg(u, v, 0.5, 0, 0.72, 0.24, 0.06) < 0 ? 1 : 0; });
fx('leaf', (x, y) => { const [u, v] = rot(x, y, 0.6); return max(hypot(u, v - 0.55) - 1.05, hypot(u, v + 0.55) - 1.05) < 0 && abs(v) > 0.045 ? 1 : 0; });
fx('ring', (x, y) => exp(-(((hypot(x, y) - 0.7) / 0.12) ** 2)));

/* ---- layered pictures, coordinates -1..1, y down ---- */
function render(size, draw) {
  const aa = 2 / size;
  return tex(size, size, (i, j) => {
    const x = (i / size) * 2 - 1, y = (j / size) * 2 - 1; let r = 0, g = 0, b = 0, a = 0;
    const put = (c, k) => { k = cl(k); if (k <= 0) return; const n = k + a * (1 - k); r = (c[0] * k + r * a * (1 - k)) / n; g = (c[1] * k + g * a * (1 - k)) / n; b = (c[2] * k + b * a * (1 - k)) / n; a = n; };
    const fill = (c, d, k = 1) => put(c, cl(0.5 - d / aa) * k);
    draw(x, y, { put, fill, line: (d) => fill(INK, d - 0.055), glow: (c, d, w, k = 1) => put(c, exp(-max(d, 0) / w) * k), grad: (c1, c2, d, y0 = -0.8, y1 = 0.8) => fill(mixc(c1, c2, cl((y - y0) / (y1 - y0))), d) });
    a *= 1 - smooth(0.93, 1, max(abs(x), abs(y))); return [r, g, b, a];
  }, 2);
}
const INK = [28, 22, 38], W = [255, 255, 255], mixc = (a, b, t) => [mix(a[0], b[0], t), mix(a[1], b[1], t), mix(a[2], b[2], t)];
const Y = [255, 214, 74], O = [255, 128, 40], R = [235, 64, 72];
const eyes = (L, x, y, dx, cy, r = 0.12, look = 0.02) => { const u = abs(x) - dx; L.fill(INK, ell(u, y - cy, r, r * 1.2)); L.fill(W, hypot(x - dx - look + 0.04, y - cy + 0.05) - r * 0.36); L.fill(W, hypot(x + dx - look + 0.04, y - cy + 0.05) - r * 0.36); };
const blush = (L, x, y, dx, cy) => L.fill([255, 120, 140], ell(abs(x) - dx, y - cy, 0.1, 0.06), 0.55);
const smile = (L, x, y, cy, r = 0.1) => L.fill(INK, max(abs(hypot(x, y - cy) - r) - 0.022, cy + 0.02 - y));
const FIGS = {
  dragon: (x, y, L) => {
    const wing = poly(abs(x), y, [[0.28, 0.1], [0.5, -0.42], [0.95, -0.5], [0.86, -0.12], [0.92, 0.18], [0.66, 0.1], [0.54, 0.34]]) - 0.02, head = ell(x, y + 0.2, 0.48, 0.42), snout = ell(x, y - 0.02, 0.34, 0.22), body = ell(x, y - 0.5, 0.36, 0.36), horn = poly(abs(x), y, [[0.16, -0.5], [0.38, -0.92], [0.4, -0.42]]) - 0.02, all = min(head, snout, body);
    L.line(wing); L.grad([255, 150, 70], [214, 62, 40], wing, -0.5, 0.3); L.line(horn); L.grad([255, 240, 205], [225, 180, 120], horn, -0.9, -0.4);
    L.line(all); L.grad([255, 120, 84], [196, 40, 52], all, -0.6, 0.8); L.fill([255, 214, 140], ell(x, y - 0.54, 0.22, 0.27)); for (const k of [0.42, 0.55, 0.68]) L.fill([214, 150, 90], max(abs(y - k) - 0.014, abs(x) - 0.17)); L.fill([255, 158, 118], snout + 0.05); L.fill(INK, ell(abs(x) - 0.1, y + 0.02, 0.03, 0.04)); eyes(L, x, y, 0.24, -0.26, 0.105); smile(L, x, y, 0.05, 0.07);
  },
  owl: (x, y, L) => {
    const body = min(ell(x, y - 0.1, 0.62, 0.72), poly(abs(x), y, [[0.2, -0.5], [0.56, -0.86], [0.6, -0.2]]) - 0.03);
    L.line(body); L.grad([150, 104, 74], [92, 58, 48], body); L.fill([232, 204, 160], ell(x, y - 0.38, 0.4, 0.4)); for (let k = 0; k < 3; k++) for (let i = -2; i <= 2; i++) { const cx = i * 0.2 + (k % 2) * 0.1, cy = 0.26 + k * 0.16; if (hypot(cx / 0.36, (cy - 0.38) / 0.36) < 0.95) L.fill([176, 126, 88], max(hypot(x - cx, y - cy) - 0.07, cy - y)); }
    const u = abs(x) - 0.25; L.fill(INK, hypot(u, y + 0.18) - 0.29); L.fill([255, 244, 214], hypot(u, y + 0.18) - 0.25); L.fill([255, 176, 46], hypot(u, y + 0.18) - 0.18); L.fill(INK, hypot(u, y + 0.18) - 0.11); L.fill(W, hypot(x - 0.21, y + 0.23) - 0.045); L.fill(W, hypot(x + 0.29, y + 0.23) - 0.045);
    const b = poly(x, y, [[-0.09, -0.04], [0.09, -0.04], [0, 0.16]]) - 0.02; L.fill(INK, b - 0.03); L.fill(O, b);
  },
  cat: (x, y, L) => {
    const ear = poly(abs(x), y, [[0.18, -0.42], [0.62, -0.86], [0.68, -0.1]]) - 0.03, head = ell(x, y - 0.08, 0.76, 0.62);
    L.line(min(ear, head)); L.grad([110, 116, 146], [62, 64, 92], min(ear, head)); L.fill([255, 150, 170], poly(abs(x), y, [[0.34, -0.46], [0.56, -0.68], [0.58, -0.3]])); for (const k of [-0.14, 0, 0.14]) L.fill([46, 46, 70], seg(x, y, k, -0.5, k * 0.8, -0.3, 0.035));
    const u = abs(x) - 0.32; L.fill(INK, ell(u, y - 0.04, 0.2, 0.21)); L.fill([150, 240, 120], ell(u, y - 0.04, 0.16, 0.17)); L.fill(INK, ell(u, y - 0.04, 0.055, 0.15)); L.fill(W, hypot(x - 0.27, y + 0.03) - 0.04); L.fill(W, hypot(x + 0.37, y + 0.03) - 0.04);
    L.fill([255, 150, 170], poly(x, y, [[-0.07, 0.24], [0.07, 0.24], [0, 0.32]]) - 0.02); L.fill(INK, max(abs(hypot(abs(x) - 0.09, y - 0.36) - 0.09) - 0.02, 0.37 - y)); for (const k of [0.28, 0.4]) L.fill(W, seg(abs(x), y, 0.42, k, 0.84, k + (k - 0.34) * 1.2, 0.012), 0.85);
  },
  fox: (x, y, L) => {
    const ear = poly(abs(x), y, [[0.16, -0.42], [0.6, -0.92], [0.72, -0.08]]) - 0.03, face = poly(x, y, [[-0.72, -0.2], [-0.4, -0.5], [0.4, -0.5], [0.72, -0.2], [0.5, 0.3], [0, 0.74], [-0.5, 0.3]]) - 0.09, all = min(ear, face);
    L.line(all); L.grad([255, 160, 64], [232, 96, 34], all); L.fill([70, 40, 44], poly(abs(x), y, [[0.38, -0.5], [0.58, -0.76], [0.62, -0.32]])); L.fill([255, 246, 232], max(face + 0.02, -(ell(abs(x) - 0.02, y + 0.12, 0.44, 0.44)), 0.02 - y - abs(x) * 0.2)); L.fill([255, 246, 232], max(face + 0.02, abs(x) * 1.3 - y + 0.06)); eyes(L, x, y, 0.3, 0.02, 0.1); L.fill(INK, ell(x, y - 0.6, 0.11, 0.08));
  },
  slime: (x, y, L) => {
    const d = max(ell(x, y - 0.14, 0.82, 0.76), y - 0.66) - 0.04; L.line(d); L.grad([164, 255, 140], [38, 170, 96], d, -0.6, 0.7); L.fill([210, 255, 190], ell(rot(x + 0.36, y + 0.26, 0.7)[0], rot(x + 0.36, y + 0.26, 0.7)[1], 0.09, 0.2), 0.9); L.fill([20, 120, 80], ell(x, y - 0.6, 0.6, 0.09), 0.35); eyes(L, x, y, 0.28, 0.1, 0.13); blush(L, x, y, 0.5, 0.28); smile(L, x, y, 0.2, 0.1);
  },
  ghost: (x, y, L) => {
    const w = 0.06 * sin(x * 13 + 0.6), d = max(min(hypot(x, y + 0.2) - 0.62, box(x, y - 0.25, 0.62, 0.46)), y - 0.66 - w); L.glow([140, 170, 255], d, 0.12, 0.6); L.line(d); L.grad([252, 252, 255], [168, 186, 250], d, -0.6, 0.8); eyes(L, x, y, 0.22, -0.18, 0.12); blush(L, x, y, 0.4, 0.02); L.fill(INK, ell(x, y - 0.07, 0.08, 0.11));
  },
  mushroom: (x, y, L) => {
    const stem = box(x, y - 0.44, 0.34, 0.36, 0.2), cap = max(ell(x, y - 0.06, 0.9, 0.86), y - 0.12) - 0.05; L.line(min(stem, cap)); L.grad([255, 246, 224], [226, 196, 160], stem, 0.1, 0.8); L.grad([255, 96, 90], [196, 30, 60], cap, -0.8, 0.2); for (const [a, b, r] of [[-0.42, -0.24, 0.16], [0.12, -0.52, 0.17], [0.52, -0.12, 0.13], [-0.02, -0.08, 0.09]]) L.fill([255, 244, 232], max(hypot(x - a, y - b) - r, cap + 0.02)); eyes(L, x, y, 0.14, 0.38, 0.075); smile(L, x, y, 0.45, 0.06);
  },
  frog: (x, y, L) => {
    const e = hypot(abs(x) - 0.4, y + 0.36) - 0.27, h = ell(x, y - 0.18, 0.84, 0.56), d = min(e, h); L.line(d); L.grad([140, 226, 104], [50, 150, 80], d); L.fill([226, 250, 190], max(ell(x, y - 0.46, 0.6, 0.34), h + 0.03)); const u = abs(x) - 0.4; L.fill(W, hypot(u, y + 0.38) - 0.19); L.fill(INK, hypot(u, y + 0.36) - 0.12); L.fill(W, hypot(x - 0.36, y + 0.42) - 0.045); L.fill(W, hypot(x + 0.44, y + 0.42) - 0.045); L.fill(INK, max(abs(ell(x, y - 0.02, 0.44, 0.24)) - 0.024, 0.08 - y)); blush(L, x, y, 0.58, 0.14);
  },
  penguin: (x, y, L) => {
    const foot = ell(abs(x) - 0.26, y - 0.8, 0.22, 0.09), arm = ell(...rot(abs(x) - 0.62, y - 0.2, 0.35), 0.14, 0.36), b = ell(x, y - 0.02, 0.62, 0.8); L.line(min(b, foot, arm)); L.fill(O, foot); L.grad([70, 84, 120], [30, 36, 62], min(b, arm)); L.fill([248, 250, 255], min(ell(x, y - 0.3, 0.44, 0.46), ell(abs(x) - 0.2, y + 0.24, 0.24, 0.27))); eyes(L, x, y, 0.2, -0.22, 0.09); const k = poly(x, y, [[-0.12, -0.08], [0.12, -0.08], [0, 0.08]]) - 0.03; L.fill([255, 170, 50], k); blush(L, x, y, 0.36, -0.02);
  },
  bee: (x, y, L) => {
    const wing = ell(...rot(abs(x) - 0.32, y + 0.52, 0.5), 0.2, 0.36), b = ell(x, y - 0.12, 0.74, 0.56); L.line(wing); L.fill([206, 236, 255], wing, 0.95); L.line(b); L.grad([255, 226, 90], [246, 166, 36], b, -0.4, 0.7); for (const k of [-0.46, 0.46]) L.fill([52, 38, 46], max(abs(x - k + (k > 0 ? 1 : -1) * 0.05 * cos(y * 3)) - 0.085, b + 0.005)); L.fill(INK, seg(abs(x), y, 0.1, -0.4, 0.2, -0.66, 0.025)); L.fill(INK, hypot(abs(x) - 0.2, y + 0.68) - 0.06); eyes(L, x, y, 0.19, 0.06, 0.1); smile(L, x, y, 0.2, 0.08); blush(L, x, y, 0.3, 0.26);
  },
  sword: (x, y, L) => {
    const [u, v] = rot(x, y, -PI / 4), bl = poly(u, v, [[-0.13, 0.36], [-0.13, -0.86], [0, -1.08], [0.13, -0.86], [0.13, 0.36]]), g = box(u, v - 0.42, 0.36, 0.075, 0.07), h = box(u, v - 0.68, 0.065, 0.24, 0.04), p = hypot(u, v - 0.96) - 0.11; L.line(min(bl, g, h, p)); L.fill(u < 0 ? [236, 244, 255] : [150, 176, 214], bl); L.fill([110, 134, 176], max(abs(u) - 0.02, bl + 0.05)); L.fill([120, 70, 52], h); L.grad(Y, O, min(g, p), -0.2, 0.9); L.fill([90, 200, 255], hypot(u, v - 0.42) - 0.07);
  },
  shield: (x, y, L) => {
    const s = (k) => max(poly(x, y, [[-0.7 * k, -0.62 * k], [0, -0.82 * k], [0.7 * k, -0.62 * k], [0.62 * k, 0.16 * k], [0.36 * k, 0.6 * k], [0, 0.88 * k], [-0.36 * k, 0.6 * k], [-0.62 * k, 0.16 * k]])) - 0.03; L.line(s(1)); L.grad([255, 226, 120], [200, 130, 40], s(1)); L.fill(x < 0 ? [72, 134, 236] : [44, 92, 190], s(0.8)); L.fill([255, 232, 150], star(x, y, 4, 0.42, 0.13));
  },
  crown: (x, y, L) => {
    const c = poly(x, y, [[-0.78, -0.36], [-0.4, 0.04], [0, -0.66], [0.4, 0.04], [0.78, -0.36], [0.64, 0.56], [-0.64, 0.56]]) - 0.04, b = min(hypot(abs(x) - 0.78, y + 0.42) - 0.1, hypot(x, y + 0.72) - 0.11); L.line(min(c, b)); L.grad([255, 238, 130], [238, 150, 36], c, -0.6, 0.6); L.fill([255, 244, 180], b); L.fill([200, 112, 30], max(abs(y - 0.3) - 0.025, c)); L.fill(R, box(...rot(x, y - 0.44, PI / 4), 0.075, 0.075)); L.fill([90, 200, 255], hypot(abs(x) - 0.36, y - 0.44) - 0.06);
  },
  gem: (x, y, L) => {
    const v = [[-0.76, -0.22], [-0.44, -0.62], [0.44, -0.62], [0.76, -0.22], [0, 0.78]], d = poly(x, y, v) - 0.02; L.glow([90, 200, 255], d, 0.1, 0.5); L.line(d); L.grad([150, 236, 255], [40, 120, 230], d, -0.6, 0.8); L.fill([210, 250, 255], poly(x, y, [[-0.44, -0.6], [0.44, -0.6], [0.26, -0.24], [-0.26, -0.24]]), 0.85); L.fill([24, 84, 190], poly(x, y, [[0.28, -0.2], [0.72, -0.2], [0.03, 0.7]]), 0.55); L.fill([190, 244, 255], poly(x, y, [[-0.72, -0.2], [-0.28, -0.2], [-0.03, 0.7]]), 0.5); L.fill(W, star(x + 0.36, y + 0.42, 4, 0.2, 0.05));
  },
  flame: (x, y, L) => {
    const f = (k, oy) => { const Yy = (y / 0.9 - oy) / k, w = 0.1 * sin(Yy * 5 + 1.2) * (0.6 - Yy), X = x / 0.9 / k + w; return (Yy < 0.2 ? poly(X, Yy, [[0, -1], [0.22, -0.56], [0.44, -0.16], [0.56, 0.24], [-0.56, 0.24], [-0.4, -0.12], [-0.16, -0.46]]) : hypot(X, Yy - 0.24) - 0.56) * k; }; L.glow(O, f(1, 0), 0.12, 0.7); L.line(f(1, 0)); L.grad([255, 150, 40], [226, 44, 40], f(1, 0)); L.grad([255, 230, 90], [255, 140, 40], f(0.66, 0.24)); L.fill([255, 250, 214], f(0.34, 0.46));
  },
  potion: (x, y, L) => {
    const g = min(hypot(x, y - 0.24) - 0.6, box(x, y + 0.42, 0.18, 0.3)), c = box(x, y + 0.76, 0.2, 0.12, 0.05), r = box(x, y + 0.54, 0.25, 0.06, 0.05); L.line(min(g, c, r)); L.fill([176, 116, 72], c); L.fill([210, 226, 255], g); L.grad([255, 110, 170], [190, 30, 110], max(hypot(x, y - 0.24) - 0.53, 0.06 + 0.04 * sin(x * 8) - y), 0, 0.8); L.fill([236, 244, 255], r); for (const [a, b, q] of [[-0.18, 0.4, 0.07], [0.14, 0.26, 0.05], [0.2, 0.52, 0.08]]) L.fill([255, 190, 220], hypot(x - a, y - b) - q); L.fill(W, max(abs(hypot(x, y - 0.24) - 0.44) - 0.035, x + 0.22, y - 0.3), 0.9);
  },
  star: (x, y, L) => { const d = star(x, y - 0.06, 5, 0.78, 0.42) - 0.09; L.glow(Y, d, 0.1, 0.6); L.line(d); L.grad([255, 240, 130], [255, 170, 40], d); eyes(L, x, y, 0.17, 0.02, 0.085); blush(L, x, y, 0.32, 0.17); smile(L, x, y, 0.12, 0.07); },
  heart: (x, y, L) => { const d = heart(x / 1.3, (y - 0.06) / 1.3) * 1.3 - 0.02; L.line(d); L.grad([255, 122, 150], [220, 30, 80], d, -0.7, 0.7); L.fill([255, 206, 220], ell(...rot(x + 0.42, y + 0.34, 0.7), 0.1, 0.19), 0.95); },
  skull: (x, y, L) => { const d = min(ell(x, y + 0.14, 0.7, 0.62), box(x, y - 0.46, 0.38, 0.28, 0.12)); L.line(d); L.grad([252, 250, 240], [196, 190, 196], d); L.fill(INK, ell(abs(x) - 0.29, y + 0.06, 0.18, 0.2)); L.fill([120, 230, 255], hypot(abs(x) - 0.29, y + 0.04) - 0.07); L.fill(INK, poly(x, y, [[0, 0.12], [0.09, 0.28], [-0.09, 0.28]]) - 0.01); for (const k of [-0.19, 0, 0.19]) L.fill(INK, box(x - k, y - 0.6, 0.018, 0.15)); },
  moon: (x, y, L) => { const d = max(hypot(x, y) - 0.78, -(hypot(x - 0.42, y + 0.14) - 0.62)); L.glow([170, 170, 255], d, 0.1, 0.55); L.line(d); L.grad([255, 250, 214], [196, 176, 255], d); for (const [a, b, r] of [[-0.46, 0.1, 0.09], [-0.24, 0.46, 0.07], [-0.36, -0.34, 0.06]]) L.fill([206, 190, 226], hypot(x - a, y - b) - r); const s = star(x - 0.42, y + 0.2, 5, 0.24, 0.11); L.fill(INK, s - 0.04); L.fill(Y, s); },
  wing: (x, y, L) => { // points to the left, the mirrored one to the right
    let d = 9; const f = []; for (let k = 0; k < 6; k++) { const a = -0.72 + k * 0.27, l = 1.45 - k * 0.17, [u, v] = rot(x - 0.72, y - 0.42 + k * 0.03, a + 0.2); f.push([ell(u + l / 2, v, l / 2, 0.15 - k * 0.006), k]); d = min(d, f[k][0]); } L.line(d); for (const [q, k] of f) { L.fill([90, 110, 170], q - 0.012); L.fill(mixc([255, 255, 255], [176, 200, 255], k / 6 + cl(x + 0.4) * 0.3), q + 0.015); } const j = hypot(x - 0.66, y - 0.42) - 0.17; L.fill(INK, j - 0.05); L.grad(Y, O, j, 0.2, 0.6); },
  bolt: (x, y, L) => { const d = poly(x, y, [[0.2, -0.9], [-0.56, 0.12], [-0.08, 0.12], [-0.22, 0.9], [0.56, -0.2], [0.08, -0.2]]) - 0.03; L.glow([110, 180, 255], d, 0.12, 0.7); L.line(d); L.grad([255, 252, 190], [255, 180, 40], d); },
};
const shots = [];
for (const k in FIGS) { const t = render(128, (x, y, L) => FIGS[k](x / 0.9, y / 0.9, L)); shots.push(t); save('fig/' + k, t); save('fig/' + k + '-r', mirror(t)); }

/* ---- window: nine-slice panels and icons ---- */
const plain = (n, f) => tex(n, n, (i, j) => cl(f(i, j)), 1), rr = (r, S) => (i, j) => box(i - S / 2, j - S / 2, S / 2, S / 2, r), ring = (d, w) => abs(d) - w;
save('ui/round', plain(32, (i, j) => 0.5 - rr(8, 32)(i, j)));
save('ui/border', plain(32, (i, j) => 0.5 - max(rr(8, 32)(i, j), -rr(8, 32)(i, j) - 1.2)));
save('ui/circle', plain(64, (i, j) => 0.5 - (hypot(i - 32, j - 32) - 31)));
const ICONS = {
  close: (x, y) => { const [u, v] = rot(x, y, PI / 4); return min(box(u, v, 0.72, 0.085, 0.08), box(u, v, 0.085, 0.72, 0.08)); },
  check: (x, y) => min(seg(x, y, -0.55, 0.05, -0.15, 0.45, 0.1), seg(x, y, -0.15, 0.45, 0.6, -0.42, 0.1)),
  chevron: (x, y) => min(seg(x, y, -0.5, -0.22, 0, 0.28, 0.09), seg(x, y, 0, 0.28, 0.5, -0.22, 0.09)),
  trash: (x, y) => min(min(box(x, y + 0.5, 0.6, 0.07, 0.06), box(x, y + 0.66, 0.2, 0.09, 0.05)), max(box(x, y - 0.18, 0.46, 0.55, 0.12), -box(abs(x) - 0.17, y - 0.18, 0.05, 0.32, 0.04))),
  themes: (x, y) => star(x, y - 0.05, 5, 0.86, 0.4) - 0.03,
  shape: (x, y) => min(ring(box(x, y + 0.36, 0.8, 0.3, 0.3), 0.07), ring(box(x, y - 0.46, 0.8, 0.26, 0.02), 0.07)),
  color: (x, y) => max(ell(x, y, 0.84, 0.76), -(hypot(x - 0.36, y - 0.42) - 0.24), -(hypot(x + 0.44, y + 0.04) - 0.13), -(hypot(x + 0.12, y + 0.4) - 0.13), -(hypot(x - 0.36, y + 0.3) - 0.13)),
  material: (x, y) => min(poly(x, y, [[0, -0.9], [0.5, 0], [-0.5, 0]]), hypot(x, y - 0.24) - 0.555),
  frame: (x, y) => min(ring(box(x, y, 0.74, 0.62, 0.16), 0.08), ring(box(x, y, 0.44, 0.32, 0.06), 0.04)),
  figure: (x, y) => min(ell(x, y - 0.32, 0.42, 0.36), ell(abs(x) - 0.62, y + 0.04, 0.17, 0.22), ell(abs(x) - 0.25, y + 0.42, 0.18, 0.24)),
  own: (x, y) => min(ring(box(x, y, 0.82, 0.68, 0.18), 0.07), max(poly(x, y, [[-0.62, 0.5], [-0.2, -0.1], [0.08, 0.24], [0.28, 0.02], [0.62, 0.5]]), y - 0.5), hypot(x - 0.36, y + 0.32) - 0.14),
  news: (x, y) => min(max(ell(x, y + 0.12, 0.5, 0.62), y - 0.4), box(x, y - 0.4, 0.68, 0.08, 0.07), max(hypot(x, y - 0.56) - 0.2, 0.52 - y), hypot(x, y + 0.76) - 0.11),
  motion: (x, y) => poly(x, y, [[0.16, -0.86], [-0.5, 0.14], [-0.06, 0.14], [-0.2, 0.86], [0.5, -0.2], [0.06, -0.2]]) - 0.03,
  text: (x, y) => min(box(x, y + 0.6, 0.62, 0.1, 0.03), box(x, y - 0.04, 0.1, 0.72, 0.03)),
  share: (x, y) => min(hypot(x - 0.5, y + 0.52) - 0.24, hypot(x + 0.54, y) - 0.24, hypot(x - 0.5, y - 0.52) - 0.24, seg(x, abs(y), -0.5, 0, 0.5, 0.52, 0.055)),
  gear: (x, y) => { const r = hypot(x, y), a = ((atan2(y, x) + PI) / (2 * PI)) * 8, k = abs((a % 1) - 0.5); return max(r - mix(0.8, 0.56, smooth(0.22, 0.34, k)), 0.25 - r); },
};
const iconShots = [];
for (const k in ICONS) iconShots.push(save('ui/icon-' + k, render(64, (x, y, L) => L.fill(W, ICONS[k](x, y)))));

const logo = (n) => render(n, (x, y, L) => {
  const d = box(x, y, 0.9, 0.9, 0.3); L.fill(mixc([44, 36, 76], [16, 16, 30], (y + 1) / 2), d); L.fill([150, 110, 255], ring(d + 0.05, 0.028));
  const b = box(x, y - 0.42, 0.66, 0.17, 0.17); L.fill([10, 10, 18], b - 0.05); L.fill([54, 46, 86], b); L.fill(mixc([86, 90, 255], [214, 96, 255], cl((x + 0.66) / 1)), max(b, x - 0.26)); L.fill(O, max(b, 0.26 - x, x - 0.46)); L.fill(W, max(box(x, y - 0.35, 0.56, 0.035, 0.035), x - 0.2), 0.45);
  if (d > -0.08) return; const s = star(x, y + 0.24, 4, 0.5, 0.16); L.glow([190, 130, 255], s, 0.12, 0.8); L.fill(mixc(W, [214, 180, 255], cl((y + 0.7) * 1.1)), s); const t = star(x - 0.44, y + 0.52, 4, 0.18, 0.05); L.fill(Y, t); const q = star(x + 0.44, y - 0.02, 4, 0.13, 0.04); L.fill(Y, q);
});
save('logo', logo(128)); const big = logo(400); fs.writeFileSync(path.join(__dirname, 'logo-400.png'), png(big.px, 400, 400));

if (process.argv[2]) {
  const sheet = (list, cols, name) => { const cw = list[0].w, ch = list[0].h, w = cw * cols, h = ch * Math.ceil(list.length / cols), px = new Uint8ClampedArray(w * h * 4); list.forEach((t, n) => { for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) { const o = ((floor(n / cols) * ch + y) * w + (n % cols) * cw + x) * 4, s = (y * cw + x) * 4, a = t.px[s + 3] / 255; for (let c = 0; c < 3; c++) px[o + c] = t.px[s + c] * a + 52 * (1 - a); px[o + 3] = 255; } }); fs.writeFileSync(path.join(process.argv[2], name + '.png'), png(px, w, h)); };
  sheet(shots, 6, 'figures'); sheet(iconShots, 7, 'icons');
  sheet(Object.keys(FILLS).map((k) => tex(256, 64, (i, j) => { const v = cl(FILLS[k](i / 256, j / 64)); return [v * 170, v * 90, v * 255, 1]; }, 1)), 2, 'fills');
}
