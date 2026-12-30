/* Turns scenes of the stand-in client into PNG files with Edge: masks, gradients, repeating textures, additive blending. */
'use strict';
const fs = require('fs'), path = require('path'), os = require('os'), { spawn } = require('child_process'), { png } = require('../util.js'), { ADDON } = require('./wow.js');
const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', cache = {};
function uri(p) {
  if (cache[p]) return cache[p];
  // Shown smaller, a page can hold many of them.
  if (/\.blp$/.test(p)) { const C = require('../converter-core.js'), d = C.decodeBlp(new Uint8Array(fs.readFileSync(path.join(process.env.ADDONS, p.replace(/^Interface\\AddOns\\/, '').replace(/\\/g, '/'))))); const k = Math.max(1, d.W / 512), a = d.W / k, c = d.H / k, small = Buffer.from(C.resize(d.px, d.W, d.H, a, c).buffer); return (cache[p] = [a, c, small.toString('base64')]); }
  const file = path.join(ADDON, p.replace(/^Interface\\AddOns\\XPAtelier\\/, '').replace(/\\/g, '/')), b = fs.readFileSync(/\.tga$/.test(file) ? file : file + '.tga'), w = b.readUInt16LE(12), h = b.readUInt16LE(14), px = new Uint8ClampedArray(w * h * 4);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { const s = 18 + ((h - 1 - y) * w + x) * 4, o = (y * w + x) * 4; px[o] = b[s + 2]; px[o + 1] = b[s + 1]; px[o + 2] = b[s]; px[o + 3] = b[s + 3]; }
  return (cache[p] = [w, h, Buffer.from(px.buffer).toString('base64')]);
}
/* runs in the browser */
function client(ops, T, S, ox, oy) {
  const cv = document.getElementById('c'), g = cv.getContext('2d', { willReadFrequently: true }), tex = {};
  for (const k in T) { const s = atob(T[k][2]), p = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) p[i] = s.charCodeAt(i); tex[k] = { w: T[k][0], h: T[k][1], p }; }
  const out = [0, 0, 0, 0];
  const sample = (t, u, v, rep) => {
    const x = u * t.w - 0.5, y = v * t.h - 0.5, x0 = Math.floor(x), y0 = Math.floor(y), fx = x - x0, fy = y - y0; out[0] = out[1] = out[2] = out[3] = 0;
    for (let j = 0; j < 2; j++) for (let i = 0; i < 2; i++) { let a = x0 + i, b = Math.max(0, Math.min(t.h - 1, y0 + j)); a = rep ? ((a % t.w) + t.w) % t.w : Math.max(0, Math.min(t.w - 1, a)); const k = (i ? fx : 1 - fx) * (j ? fy : 1 - fy), o = (b * t.w + a) * 4; for (let c = 0; c < 4; c++) out[c] += t.p[o + c] * k; }
  };
  for (const o of ops) {
    let [x, y, w, h] = o.r; x -= ox; y -= oy; g.save();
    const cl = o.clip && [o.clip[0] - ox, o.clip[1] - oy, o.clip[2], o.clip[3]];
    if (cl) { g.beginPath(); g.rect(cl[0] * S, cl[1] * S, cl[2] * S, cl[3] * S); g.clip(); }
    if (o.model) { g.globalAlpha = o.a; g.fillStyle = '#5a4d86'; g.beginPath(); g.arc((x + w / 2) * S, (y + h / 2) * S, (w / 3.2) * S, 0, 7); g.fill(); g.fillStyle = '#fff'; g.font = 10 * S + 'px Segoe UI'; g.textAlign = 'center'; g.fillText('3D', (x + w / 2) * S, (y + h / 2 + 4) * S); g.restore(); continue; }
    if (o.text !== undefined) {
      g.globalAlpha = o.a * o.c[3]; g.font = `${o.size * S}px "Segoe UI"`; g.textBaseline = 'middle';
      const parts = (s) => { const r = []; let c = null; for (const p of s.split(/(\|cff[0-9a-fA-F]{6}|\|r)/)) { if (/^\|cff/.test(p)) c = '#' + p.slice(4); else if (p === '|r') c = null; else if (p) r.push([p.replace(/\|\|/g, '|'), c]); } return r; };
      const wide = (s) => parts(s).reduce((a, p) => a + g.measureText(p[0]).width / S, 0), room = w - 2 * o.inset; let lines = [];
      for (const para of o.text.split('\n')) { if (!o.wraps) { lines.push(para); continue; } let cur = ''; for (const wd of para.split(' ')) { const n = cur ? cur + ' ' + wd : wd; if (cur && wide(n) > room + 2) { lines.push(cur); cur = wd; } else cur = n; } lines.push(cur); }
      if (o.mid || room > 0 && !o.wraps && o.just === 'LEFT' && wide(lines[0]) > room + 6) { g.beginPath(); g.rect((x + o.inset) * S, y * S - 9, room * S, h * S + 18); g.clip(); }
      lines.forEach((s, n) => { const lw = wide(s); let px = o.just === 'LEFT' ? x + o.inset : o.just === 'RIGHT' ? x + w - lw : x + (w - lw) / 2; const py = o.mid ? y + h / 2 : y + (n + 0.5) * o.size * 1.2; for (const [p, c] of parts(s)) { if (/OUTLINE/.test(o.outline || '')) { g.strokeStyle = '#000'; g.lineJoin = 'round'; g.lineWidth = (/THICK/.test(o.outline) ? 4 : 2.4) * S; g.strokeText(p, px * S, py * S); } g.fillStyle = c || `rgb(${o.c.slice(0, 3).map((v) => v * 255).join()})`; g.fillText(p, px * S, py * S); px += g.measureText(p).width / S; } });
      g.restore(); continue;
    }
    let bx = x, by = y, bw = w, bh = h; if (o.rot) { const d = Math.hypot(w, h); bx = x + w / 2 - d / 2; by = y + h / 2 - d / 2; bw = bh = d; }
    let X0 = Math.max(0, Math.round(bx * S)), Y0 = Math.max(0, Math.round(by * S)), X1 = Math.min(cv.width, Math.round((bx + bw) * S)), Y1 = Math.min(cv.height, Math.round((by + bh) * S));
    if (cl) { X0 = Math.max(X0, Math.round(cl[0] * S)); Y0 = Math.max(Y0, Math.round(cl[1] * S)); X1 = Math.min(X1, Math.round((cl[0] + cl[2]) * S)); Y1 = Math.min(Y1, Math.round((cl[1] + cl[3]) * S)); }
    g.restore(); if (X1 <= X0 || Y1 <= Y0) continue;
    const im = g.getImageData(X0, Y0, X1 - X0, Y1 - Y0), D = im.data, t = o.tex && tex[o.tex], cs = o.rot ? Math.cos(o.rot) : 1, sn = o.rot ? Math.sin(o.rot) : 0;
    for (let j = Y0; j < Y1; j++) for (let i = X0; i < X1; i++) {
      const wx = (i + 0.5) / S, wy = (j + 0.5) / S; let u = wx - x, v = wy - y;
      if (o.rot) { const a = u - w / 2, b = v - h / 2; u = a * cs - b * sn + w / 2; v = a * sn + b * cs + h / 2; if (u < 0 || v < 0 || u > w || v > h) continue; }
      const U = u / w; let r = 255, gg = 255, b = 255, a = 255;
      if (t) { let tu, tv; if (o.slice) { const m = o.slice, f = (p, len, n) => (p < m ? p : p > len - m ? n - (len - p) : m + ((p - m) / Math.max(0.01, len - 2 * m)) * (n - 2 * m)) / n; tu = f(u, w, t.w); tv = f(v, h, t.h); } else { tu = o.tc[0] + (o.tc[1] - o.tc[0]) * U; tv = o.tc[2] + ((o.tc[3] - o.tc[2]) * v) / h; } sample(t, tu, tv, o.wrap); [r, gg, b, a] = out; }
      let k = (a / 255) * o.a * (o.c2 ? o.c[3] + (o.c2[3] - o.c[3]) * U : o.c[3]);
      for (const m of o.masks) { sample(tex[m.tex], (wx + ox - m.r[0]) / m.r[2], (wy + oy - m.r[1]) / m.r[3], false); k *= out[3] / 255; }
      if (k <= 0.002) continue; const c = (n) => (o.c2 ? o.c[n] + (o.c2[n] - o.c[n]) * U : o.c[n]), q = ((j - Y0) * im.width + i - X0) * 4;
      r *= c(0); gg *= c(1); b *= c(2);
      if (o.add) { D[q] += r * k; D[q + 1] += gg * k; D[q + 2] += b * k; } else { D[q] += (r - D[q]) * k; D[q + 1] += (gg - D[q + 1]) * k; D[q + 2] += (b - D[q + 2]) * k; }
    }
    g.putImageData(im, X0, Y0);
  }
}
/* shots: [{ file, ops, x, y, w, h, scale, back, html }] ; html may contain {{canvas}} */
module.exports = async function paint(shots) {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'xpatelier-')), todo = [...shots];
  const one = (s, n) => new Promise((ok, no) => {
    const T = {}; for (const o of s.ops) { if (o.tex) T[o.tex] = uri(o.tex); for (const m of o.masks || []) T[m.tex] = uri(m.tex); }
    const S = s.scale || 1, W = Math.round(s.w * S), H = Math.round(s.h * S), canvas = `<canvas id=c width=${W} height=${H}></canvas>`;
    const run = `<script>{const g=document.getElementById('c').getContext('2d',{willReadFrequently:true}),b=${JSON.stringify(s.back || ['#4a6b57', '#2c3d4f', '#6b5139'])},q=g.createLinearGradient(0,0,${W},${H});b.forEach((c,i)=>q.addColorStop(i/Math.max(1,b.length-1),c));g.fillStyle=q;g.fillRect(0,0,${W},${H})}(${client})(${JSON.stringify(s.ops)},${JSON.stringify(T)},${S},${s.x},${s.y})</script>`;
    const f = path.join(tmp, n + '.html'), [pw, ph] = s.page || [W, H]; fs.writeFileSync(f, `<!doctype html><meta charset=utf-8><style>body{margin:0;overflow:hidden}canvas{display:block}</style>${(s.html || '{{canvas}}').replace('{{canvas}}', canvas)}${run}`);
    spawn(EDGE, ['--headless', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1', `--window-size=${pw},${ph}`, '--virtual-time-budget=60000', '--user-data-dir=' + path.join(tmp, 'p' + n), '--screenshot=' + path.resolve(s.file), 'file:///' + f.replace(/\\/g, '/')], { stdio: 'ignore' }).on('exit', ok).on('error', no);
  });
  let n = 0; await Promise.all([0, 1, 2, 3].map(async () => { while (todo.length) await one(todo.shift(), n++); }));
};
