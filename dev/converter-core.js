/* XP Atelier converter core. Runs in the browser and in Node; no dependencies, no network access.
 * GIF decoding, resizing, sprite sheet planning, BLP2/TGA encoding, ZIP writing, library files. */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.XPACore = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  const LIMITS = { fileBytes: 64 * 1024 * 1024, side: 4096, frames: 3000 };
  const LIBRARY_FOLDER = 'XPAtelier_Library';
  const INTERFACES = '16001, 16002';

  /* ---------- GIF ---------- */

  function isGif(b) {
    return b.length > 13 && b[0] === 0x47 && b[1] === 0x49 && b[2] === 0x46 && b[3] === 0x38;
  }

  /** Reads the block structure only. Pixel data is decoded later, frame by frame. */
  function parseGif(b) {
    if (!isGif(b)) throw new Error('not-a-gif');
    const u16 = (p) => b[p] | (b[p + 1] << 8);
    const w = u16(6), h = u16(8), flags = b[10];
    if (!w || !h || w > LIMITS.side || h > LIMITS.side) throw new Error('bad-size');
    let p = 13, gct = null;
    if (flags & 0x80) {
      const n = 3 * (2 << (flags & 7));
      gct = b.subarray(p, p + n);
      p += n;
    }
    const frames = [];
    let gce = { dispose: 0, delay: 0, trans: -1 };
    const skipBlocks = () => {
      while (p < b.length && b[p] !== 0) p += b[p] + 1;
      p++;
    };
    while (p < b.length) {
      const tag = b[p++];
      if (tag === 0x3b) break;
      if (tag === 0x21) {
        const label = b[p++];
        if (label === 0xf9 && b[p] >= 4) {
          const f = b[p + 1];
          gce = { dispose: (f >> 2) & 7, delay: u16(p + 2) * 10, trans: f & 1 ? b[p + 4] : -1 };
        }
        skipBlocks();
      } else if (tag === 0x2c) {
        if (p + 9 > b.length) break;
        const fr = { x: u16(p), y: u16(p + 2), w: u16(p + 4), h: u16(p + 6), ...gce };
        const f = b[p + 8];
        p += 9;
        fr.interlace = !!(f & 0x40);
        fr.pal = gct;
        if (f & 0x80) {
          const n = 3 * (2 << (f & 7));
          fr.pal = b.subarray(p, p + n);
          p += n;
        }
        fr.data = p;
        p++;
        skipBlocks();
        // Same rule as every browser: 0 and 10 ms mean "unspecified".
        if (fr.delay <= 10) fr.delay = 100;
        if (fr.pal && fr.w && fr.h) frames.push(fr);
        if (frames.length > LIMITS.frames) throw new Error('too-many-frames');
        gce = { dispose: 0, delay: 0, trans: -1 };
      } else if (tag !== 0) break;
    }
    if (!frames.length) throw new Error('no-frames');
    return { w, h, frames, bytes: b, delays: frames.map((f) => f.delay) };
  }

  function lzw(b, p, count) {
    const out = new Uint8Array(count);
    const min = b[p++];
    if (min < 1 || min > 11) return out;
    const clear = 1 << min, end = clear + 1;
    const prefix = new Uint16Array(4096), suffix = new Uint8Array(4096), stack = new Uint8Array(4097);
    for (let i = 0; i < clear; i++) suffix[i] = i;
    let size = min + 1, next = clear + 2, prev = -1, first = 0, bits = 0, nbits = 0, o = 0, left = 0;
    while (o < count) {
      while (nbits < size) {
        if (left === 0) {
          left = b[p++];
          if (!left) return out; // terminator or truncated file
        }
        if (p >= b.length) return out;
        bits |= b[p++] << nbits;
        nbits += 8;
        left--;
      }
      let code = bits & ((1 << size) - 1);
      bits >>>= size;
      nbits -= size;
      if (code === clear) { size = min + 1; next = clear + 2; prev = -1; continue; }
      if (code === end) break;
      if (prev < 0) {
        if (code >= clear) return out;
        out[o++] = first = code; prev = code; continue;
      }
      const cur = code;
      let sp = 0;
      if (code >= next) {
        if (code > next) return out; // corrupt
        stack[sp++] = first; code = prev;
      }
      while (code >= clear) { stack[sp++] = suffix[code]; code = prefix[code]; }
      first = code;
      stack[sp++] = first;
      if (next < 4096) {
        prefix[next] = prev; suffix[next] = first; next++;
        if (next === 1 << size && size < 12) size++;
      }
      prev = cur;
      while (sp && o < count) out[o++] = stack[--sp];
    }
    return out;
  }

  /** Yields every composited frame. The buffer is reused, so copy or consume it at once. */
  function* gifFrames(gif) {
    const { w, h, bytes } = gif;
    const canvas = new Uint8ClampedArray(w * h * 4);
    let saved = null;
    for (const f of gif.frames) {
      if (f.dispose === 3) saved = canvas.slice();
      const idx = lzw(bytes, f.data, f.w * f.h);
      const colors = f.pal.length / 3;
      let row = 0, pass = 0;
      const start = [0, 4, 2, 1], step = [8, 8, 4, 2];
      let iy = 0;
      for (row = 0; row < f.h; row++) {
        let y = row;
        if (f.interlace) {
          while (iy >= f.h && pass < 3) { pass++; iy = start[pass]; }
          y = iy; iy += step[pass];
        }
        const cy = f.y + y;
        if (cy >= h) continue;
        for (let x = 0; x < f.w; x++) {
          const cx = f.x + x;
          if (cx >= w) break;
          const c = idx[row * f.w + x];
          if (c === f.trans || c >= colors) continue;
          const d = (cy * w + cx) * 4;
          canvas[d] = f.pal[c * 3]; canvas[d + 1] = f.pal[c * 3 + 1]; canvas[d + 2] = f.pal[c * 3 + 2]; canvas[d + 3] = 255;
        }
      }
      yield canvas;
      if (f.dispose === 2) {
        const x1 = Math.min(w, f.x + f.w), y1 = Math.min(h, f.y + f.h);
        for (let y = f.y; y < y1; y++) if (x1 > f.x) canvas.fill(0, (y * w + f.x) * 4, (y * w + x1) * 4);
      } else if (f.dispose === 3 && saved) canvas.set(saved);
    }
  }

  /* ---------- Resizing (area average, premultiplied alpha) ---------- */

  function axis(src, dst) {
    const list = [], r = src / dst;
    for (let i = 0; i < dst; i++) {
      const a = i * r, z = Math.min(src, (i + 1) * r), taps = [];
      for (let s = Math.floor(a); s < z && s < src; s++) {
        const cover = Math.min(z, s + 1) - Math.max(a, s);
        if (cover > 1e-6) taps.push(s, cover / (z - a));
      }
      list.push(taps);
    }
    return list;
  }

  function resize(src, sw, sh, dw, dh) {
    if (sw === dw && sh === dh) return new Uint8ClampedArray(src);
    const ax = axis(sw, dw), ay = axis(sh, dh);
    const tmp = new Float32Array(dw * sh * 4), out = new Uint8ClampedArray(dw * dh * 4);
    for (let y = 0; y < sh; y++) for (let x = 0; x < dw; x++) {
      const t = ax[x], o = (y * dw + x) * 4;
      for (let k = 0; k < t.length; k += 2) {
        const s = (y * sw + t[k]) * 4, a = src[s + 3] * t[k + 1];
        tmp[o] += src[s] * a; tmp[o + 1] += src[s + 1] * a; tmp[o + 2] += src[s + 2] * a; tmp[o + 3] += a;
      }
    }
    for (let y = 0; y < dh; y++) for (let x = 0; x < dw; x++) {
      const t = ay[y], o = (y * dw + x) * 4;
      let r = 0, g = 0, b = 0, a = 0;
      for (let k = 0; k < t.length; k += 2) {
        const s = (t[k] * dw + x) * 4, c = t[k + 1];
        r += tmp[s] * c; g += tmp[s + 1] * c; b += tmp[s + 2] * c; a += tmp[s + 3] * c;
      }
      if (a > 0) { out[o] = r / a; out[o + 1] = g / a; out[o + 2] = b / a; out[o + 3] = a; }
    }
    return out;
  }

  /* ---------- Planning ---------- */

  /** Smallest power-of-two sheet that holds n cells, or null. */
  function fitSheet(n, cw, ch, max) {
    let best = null;
    for (let W = 64; W <= max; W *= 2) for (let H = 64; H <= max; H *= 2) {
      const cols = Math.floor(W / cw), rows = Math.floor(H / ch);
      if (cols * rows < n) continue;
      const score = W * H + Math.abs(W - H) / 8192;
      if (!best || score < best.score) best = { W, H, cols, score };
    }
    return best;
  }

  /** Picks source frames at no more than `fps`, keeping the total duration exact. */
  function sample(delays, fps) {
    const total = delays.reduce((a, d) => a + d, 0);
    if (delays.length <= Math.ceil((total * fps) / 1000)) return delays.map((d, i) => ({ i, d }));
    const n = Math.max(1, Math.round((total * fps) / 1000)), step = total / n, out = [];
    let i = 0, end = delays[0];
    for (let k = 0; k < n; k++) {
      const t = (k + 0.5) * step;
      while (t >= end && i < delays.length - 1) end += delays[++i];
      const last = out[out.length - 1];
      if (last && last.i === i) last.d += step;
      else out.push({ i, d: step });
    }
    return out;
  }

  function plan(w, h, delays, opts) {
    const o = Object.assign({ side: 256, sheet: 2048, fps: 25 }, opts);
    let scale = Math.min(1, o.side / Math.max(w, h));
    const floor = Math.min(o.fps, 12);
    for (let guard = 0; guard < 60; guard++) {
      const cw = Math.max(4, Math.round((w * scale) / 4) * 4), ch = Math.max(4, Math.round((h * scale) / 4) * 4);
      for (let fps = o.fps; fps >= floor; fps--) {
        const picks = sample(delays, fps), s = fitSheet(picks.length, cw, ch, o.sheet);
        if (s) return { cw, ch, W: s.W, H: s.H, cols: s.cols, picks };
      }
      scale *= 0.92;
    }
    throw new Error('too-long');
  }

  /** Gives fully transparent pixels the colour of their neighbours: no dark fringes when filtered. */
  function bleed(px, W, H) {
    const src = px.slice();
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      const o = (y * W + x) * 4;
      if (src[o + 3]) continue;
      let r = 0, g = 0, b = 0, n = 0;
      for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
        const X = x + dx, Y = y + dy;
        if (X < 0 || Y < 0 || X >= W || Y >= H) continue;
        const s = (Y * W + X) * 4;
        if (src[s + 3]) { r += src[s]; g += src[s + 1]; b += src[s + 2]; n++; }
      }
      if (n) { px[o] = r / n; px[o + 1] = g / n; px[o + 2] = b / n; }
    }
    return px;
  }

  /** frames: iterable of RGBA buffers in source order. */
  function buildSheet(frames, w, h, pl, onProgress) {
    const px = new Uint8ClampedArray(pl.W * pl.H * 4);
    let opaque = true, k = 0, i = 0;
    for (const f of frames) {
      if (k >= pl.picks.length) break;
      if (pl.picks[k].i === i) {
        const cell = resize(f, w, h, pl.cw, pl.ch);
        if (opaque) for (let a = 3; a < cell.length; a += 4) if (cell[a] < 250) { opaque = false; break; }
        const cx = (k % pl.cols) * pl.cw, cy = Math.floor(k / pl.cols) * pl.ch;
        for (let y = 0; y < pl.ch; y++) px.set(cell.subarray(y * pl.cw * 4, (y + 1) * pl.cw * 4), ((cy + y) * pl.W + cx) * 4);
        k++;
        if (onProgress) onProgress(k / pl.picks.length);
      }
      i++;
    }
    if (!opaque) bleed(px, pl.W, pl.H);
    return { px, opaque };
  }

  /* ---------- DXT / BLP2 / TGA ---------- */

  const to565 = (r, g, b) => (Math.round((r * 31) / 255) << 11) | (Math.round((g * 63) / 255) << 5) | Math.round((b * 31) / 255);
  const clamp = (v) => (v < 0 ? 0 : v > 255 ? 255 : v);
  const pal = new Float64Array(12);

  function palette(c0, c1) {
    const r0 = ((c0 >> 11) * 255) / 31, g0 = (((c0 >> 5) & 63) * 255) / 63, b0 = ((c0 & 31) * 255) / 31;
    const r1 = ((c1 >> 11) * 255) / 31, g1 = (((c1 >> 5) & 63) * 255) / 63, b1 = ((c1 & 31) * 255) / 31;
    pal[0] = r0; pal[1] = g0; pal[2] = b0; pal[3] = r1; pal[4] = g1; pal[5] = b1;
    pal[6] = (2 * r0 + r1) / 3; pal[7] = (2 * g0 + g1) / 3; pal[8] = (2 * b0 + b1) / 3;
    pal[9] = (r0 + 2 * r1) / 3; pal[10] = (g0 + 2 * g1) / 3; pal[11] = (b0 + 2 * b1) / 3;
  }

  function match(blk, idx) {
    let err = 0;
    for (let i = 0; i < 16; i++) {
      let best = 1e9, bi = 0;
      for (let k = 0; k < 4; k++) {
        const dr = blk[i * 4] - pal[k * 3], dg = blk[i * 4 + 1] - pal[k * 3 + 1], db = blk[i * 4 + 2] - pal[k * 3 + 2];
        const e = dr * dr * 0.9 + dg * dg * 1.6 + db * db * 0.5;
        if (e < best) { best = e; bi = k; }
      }
      idx[i] = bi;
      if (blk[i * 4 + 3]) err += best;
    }
    return err;
  }

  const idxA = new Uint8Array(16), idxB = new Uint8Array(16);

  function colorBlock(blk, out, o) {
    let n = 0, mr = 0, mg = 0, mb = 0;
    for (let i = 0; i < 64; i += 4) if (blk[i + 3]) { mr += blk[i]; mg += blk[i + 1]; mb += blk[i + 2]; n++; }
    if (!n) { for (let i = 0; i < 8; i++) out[o + i] = 0; return; }
    mr /= n; mg /= n; mb /= n;
    let rr = 0, rg = 0, rb = 0, gg = 0, gb = 0, bb = 0;
    for (let i = 0; i < 64; i += 4) if (blk[i + 3]) {
      const r = blk[i] - mr, g = blk[i + 1] - mg, b = blk[i + 2] - mb;
      rr += r * r; rg += r * g; rb += r * b; gg += g * g; gb += g * b; bb += b * b;
    }
    let ax = rr + 0.01, ay = gg + 0.01, az = bb + 0.01;
    for (let k = 0; k < 5; k++) {
      const x = rr * ax + rg * ay + rb * az, y = rg * ax + gg * ay + gb * az, z = rb * ax + gb * ay + bb * az;
      const m = Math.max(Math.abs(x), Math.abs(y), Math.abs(z));
      if (m < 1e-6) break;
      ax = x / m; ay = y / m; az = z / m;
    }
    const len = Math.hypot(ax, ay, az) || 1;
    ax /= len; ay /= len; az /= len;
    let lo = 1e9, hi = -1e9;
    for (let i = 0; i < 64; i += 4) if (blk[i + 3]) {
      const t = (blk[i] - mr) * ax + (blk[i + 1] - mg) * ay + (blk[i + 2] - mb) * az;
      if (t < lo) lo = t;
      if (t > hi) hi = t;
    }
    let c0 = to565(clamp(mr + ax * hi), clamp(mg + ay * hi), clamp(mb + az * hi));
    let c1 = to565(clamp(mr + ax * lo), clamp(mg + ay * lo), clamp(mb + az * lo));
    let idx = idxA;
    palette(c0, c1);
    const err = match(blk, idxA);
    if (c0 !== c1 && err > 0) {
      // One least-squares refinement of both end points.
      const W = [1, 0, 2 / 3, 1 / 3];
      let aa = 0, ab = 0, b2 = 0;
      const x = [0, 0, 0], y = [0, 0, 0];
      for (let i = 0; i < 16; i++) if (blk[i * 4 + 3]) {
        const a = W[idxA[i]], b = 1 - a;
        aa += a * a; ab += a * b; b2 += b * b;
        for (let c = 0; c < 3; c++) { x[c] += a * blk[i * 4 + c]; y[c] += b * blk[i * 4 + c]; }
      }
      const det = aa * b2 - ab * ab;
      if (Math.abs(det) > 1e-6) {
        const p = [0, 0, 0], q = [0, 0, 0];
        for (let c = 0; c < 3; c++) { p[c] = clamp((x[c] * b2 - y[c] * ab) / det); q[c] = clamp((y[c] * aa - x[c] * ab) / det); }
        const d0 = to565(p[0], p[1], p[2]), d1 = to565(q[0], q[1], q[2]);
        palette(d0, d1);
        if (match(blk, idxB) < err) { c0 = d0; c1 = d1; idx = idxB; }
      }
    }
    // c0 > c1 selects the four-colour mode in DXT1.
    let flip = 0;
    if (c0 < c1) { const t = c0; c0 = c1; c1 = t; flip = 1; }
    out[o] = c0; out[o + 1] = c0 >> 8; out[o + 2] = c1; out[o + 3] = c1 >> 8;
    for (let r = 0; r < 4; r++) {
      let v = 0;
      for (let c = 0; c < 4; c++) v |= (c0 === c1 ? 0 : idx[r * 4 + c] ^ flip) << (c * 2);
      out[o + 4 + r] = v;
    }
  }

  function alphaBlock(blk, out, o) {
    let lo = 255, hi = 0;
    for (let i = 3; i < 64; i += 4) { if (blk[i] < lo) lo = blk[i]; if (blk[i] > hi) hi = blk[i]; }
    out[o] = hi; out[o + 1] = lo;
    let bitsLo = 0, bitsHi = 0;
    if (hi > lo) for (let i = 0; i < 16; i++) {
      const s = Math.round(((hi - blk[i * 4 + 3]) * 7) / (hi - lo)); // 0 = hi, 7 = lo
      const code = s === 0 ? 0 : s === 7 ? 1 : s + 1;
      if (i < 8) bitsLo |= code << (i * 3);
      else bitsHi |= code << ((i - 8) * 3);
    }
    for (let k = 0; k < 3; k++) { out[o + 2 + k] = bitsLo >> (k * 8); out[o + 5 + k] = bitsHi >> (k * 8); }
  }

  function encodeBlp(px, W, H, opaque) {
    const bs = opaque ? 8 : 16, size = (W / 4) * (H / 4) * bs, head = 1172;
    const out = new Uint8Array(head + size), dv = new DataView(out.buffer);
    out.set([0x42, 0x4c, 0x50, 0x32]);
    dv.setUint32(4, 1, true);
    out[8] = 2; out[9] = opaque ? 0 : 8; out[10] = opaque ? 0 : 7; out[11] = 0;
    dv.setUint32(12, W, true); dv.setUint32(16, H, true);
    dv.setUint32(20, head, true); dv.setUint32(84, size, true);
    const blk = new Uint8Array(64);
    let o = head;
    for (let by = 0; by < H; by += 4) for (let bx = 0; bx < W; bx += 4) {
      for (let y = 0; y < 4; y++) {
        const s = ((by + y) * W + bx) * 4;
        for (let i = 0; i < 16; i++) blk[y * 16 + i] = px[s + i];
      }
      if (!opaque) { alphaBlock(blk, out, o); o += 8; }
      colorBlock(blk, out, o); o += 8;
    }
    return out;
  }

  function encodeTga(px, W, H) {
    const out = new Uint8Array(18 + W * H * 4);
    out[2] = 2;
    out[12] = W; out[13] = W >> 8; out[14] = H; out[15] = H >> 8; out[16] = 32; out[17] = 8; // bottom-up, 8 alpha bits
    for (let y = 0; y < H; y++) {
      let o = 18 + (H - 1 - y) * W * 4, s = y * W * 4;
      for (let x = 0; x < W; x++, o += 4, s += 4) { out[o] = px[s + 2]; out[o + 1] = px[s + 1]; out[o + 2] = px[s]; out[o + 3] = px[s + 3]; }
    }
    return out;
  }

  /** Decoder for the two DXT variants above; used for previews and tests. */
  function decodeBlp(b) {
    const dv = new DataView(b.buffer, b.byteOffset, b.byteLength);
    const W = dv.getUint32(12, true), H = dv.getUint32(16, true), dxt5 = b[10] === 7;
    let p = dv.getUint32(20, true);
    const px = new Uint8ClampedArray(W * H * 4);
    for (let by = 0; by < H; by += 4) for (let bx = 0; bx < W; bx += 4) {
      const al = new Array(16).fill(255);
      if (dxt5) {
        const a0 = b[p], a1 = b[p + 1];
        const lut = a0 > a1 ? [a0, a1, 6, 5, 4, 3, 2, 1].map((v, i) => (i < 2 ? v : (v * a0 + (7 - v) * a1) / 7))
          : [a0, a1, 4, 3, 2, 1, 0, 255].map((v, i) => (i < 2 || i > 5 ? v : (v * a0 + (5 - v) * a1) / 5));
        for (let i = 0; i < 16; i++) {
          const g = i < 8 ? 2 : 5, v = b[p + g] | (b[p + g + 1] << 8) | (b[p + g + 2] << 16);
          al[i] = lut[(v >> ((i % 8) * 3)) & 7];
        }
        p += 8;
      }
      palette(b[p] | (b[p + 1] << 8), b[p + 2] | (b[p + 3] << 8));
      for (let i = 0; i < 16; i++) {
        const k = (b[p + 4 + (i >> 2)] >> ((i & 3) * 2)) & 3, o = ((by + (i >> 2)) * W + bx + (i & 3)) * 4;
        px[o] = pal[k * 3]; px[o + 1] = pal[k * 3 + 1]; px[o + 2] = pal[k * 3 + 2]; px[o + 3] = al[i];
      }
      p += 8;
    }
    return { px, W, H };
  }

  /* ---------- ZIP ---------- */

  let crcTable;
  function crc32(b) {
    if (!crcTable) {
      crcTable = new Uint32Array(256);
      for (let i = 0; i < 256; i++) { let c = i; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; crcTable[i] = c >>> 0; }
    }
    let c = 0xffffffff;
    for (let i = 0; i < b.length; i++) c = crcTable[(c ^ b[i]) & 255] ^ (c >>> 8);
    return (c ^ 0xffffffff) >>> 0;
  }

  /** files: [{name, data}]; deflate is optional (raw deflate). */
  function zip(files, deflate, date) {
    const enc = new TextEncoder(), parts = [], central = [];
    const d = date || new Date();
    const time = (d.getHours() << 11) | (d.getMinutes() << 5) | (d.getSeconds() >> 1);
    const day = ((d.getFullYear() - 1980) << 9) | ((d.getMonth() + 1) << 5) | d.getDate();
    let off = 0, csize = 0;
    for (const f of files) {
      const name = enc.encode(f.name), crc = crc32(f.data);
      let body = f.data, method = 0;
      if (deflate) { const z = deflate(f.data); if (z.length < body.length) { body = z; method = 8; } }
      const common = (v, p) => {
        v.setUint16(p, 20, true); v.setUint16(p + 2, 0x0800, true); v.setUint16(p + 4, method, true);
        v.setUint16(p + 6, time, true); v.setUint16(p + 8, day, true); v.setUint32(p + 10, crc, true);
        v.setUint32(p + 14, body.length, true); v.setUint32(p + 18, f.data.length, true); v.setUint16(p + 22, name.length, true);
      };
      const lh = new Uint8Array(30 + name.length), lv = new DataView(lh.buffer);
      lv.setUint32(0, 0x04034b50, true); common(lv, 4); lh.set(name, 30);
      const ch = new Uint8Array(46 + name.length), cv = new DataView(ch.buffer);
      cv.setUint32(0, 0x02014b50, true); cv.setUint16(4, 20, true); common(cv, 6);
      cv.setUint32(42, off, true); ch.set(name, 46);
      parts.push(lh, body); central.push(ch);
      off += lh.length + body.length; csize += ch.length;
    }
    const e = new Uint8Array(22), ev = new DataView(e.buffer);
    ev.setUint32(0, 0x06054b50, true); ev.setUint16(8, files.length, true); ev.setUint16(10, files.length, true);
    ev.setUint32(12, csize, true); ev.setUint32(16, off, true);
    const all = [...parts, ...central, e], out = new Uint8Array(off + csize + 22);
    let p = 0;
    for (const a of all) { out.set(a, p); p += a.length; }
    return out;
  }

  /* ---------- Library files ---------- */

  /** Display name: no control characters and no "|" (WoW text escape codes). */
  function cleanName(s) {
    const t = String(s == null ? '' : s).replace(/[\u0000-\u001f\u007f|]/g, ' ').replace(/\s+/g, ' ').trim();
    return Array.from(t).slice(0, 40).join('') || 'GIF';
  }

  function makeId(name, taken) {
    const base = String(name).normalize('NFKD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '').slice(0, 28) || 'gif';
    let id = base, n = 2;
    while (taken.has(id)) id = base + '_' + n++;
    return id;
  }

  function luaString(s) {
    let out = '"';
    for (const c of new TextEncoder().encode(s)) {
      if (c === 34 || c === 92 || c < 32 || c === 127) out += '\\' + String(c).padStart(3, '0');
      else out += String.fromCharCode(c);
    }
    return out + '"'; // binary string: one char per UTF-8 byte
  }

  const ID = /^[a-z0-9_]{1,40}$/, FILE = /^[a-z0-9_]{1,40}\.(blp|tga)$/;
  const int = (v, a, b) => Number.isInteger(v) && v >= a && v <= b;

  /** The page's own address, so the add-on can show it. Only local files in the add-on's folder count. */
  function isConverterLink(s) {
    return typeof s === 'string' && s.length < 1000 && /^file:\/\/\/[\w%\-.~!$&'()*+,;=:@/]+\/AddOns\/XPAtelier\/Converter\/XPAtelier-Converter\.html$/i.test(s);
  }

  /** Accepts only well-formed entries, so a damaged library.json cannot inject anything. */
  function readManifest(text) {
    const m = { version: 1, gifs: [] };
    let j;
    try { j = JSON.parse(text); } catch (e) { return m; }
    if (!j || typeof j !== 'object') return m;
    if (isConverterLink(j.converter)) m.converter = j.converter;
    const seen = new Set();
    for (const g of Array.isArray(j.gifs) ? j.gifs : []) {
      if (!g || !ID.test(g.id) || seen.has(g.id) || !FILE.test(g.file)) continue;
      if (!int(g.w, 4, 4096) || !int(g.h, 4, 4096) || !int(g.sw, 64, 4096) || !int(g.sh, 64, 4096) || !int(g.cols, 1, 1024)) continue;
      if (!Array.isArray(g.d) || !g.d.length || g.d.length > LIMITS.frames || !g.d.every((d) => int(d, 1, 655350))) continue;
      seen.add(g.id);
      m.gifs.push({ id: g.id, name: cleanName(g.name), file: g.file, w: g.w, h: g.h, sw: g.sw, sh: g.sh, cols: g.cols, d: g.d.slice() });
    }
    return m;
  }

  function bin(s) {
    const b = new Uint8Array(s.length);
    for (let i = 0; i < s.length; i++) b[i] = s.charCodeAt(i);
    return b;
  }

  function libraryFiles(m) {
    const enc = new TextEncoder();
    const delays = (d) => (d.every((v) => v === d[0]) ? `n = ${d.length}, d = ${d[0]}` : `n = ${d.length}, d = { ${d.join(', ')} }`);
    let lua = '-- Written by the XP Atelier converter. Your own pictures live here, so add-on updates never touch them.\nXPAtelierLibrary = {\n\tversion = 1,\n';
    if (isConverterLink(m.converter)) lua += `\tconverter = "${m.converter}",\n`;
    lua += '\tgifs = {\n';
    for (const g of m.gifs) lua += `\t\t{ id = "${g.id}", name = ${luaString(g.name)}, file = "${g.file}", w = ${g.w}, h = ${g.h}, sw = ${g.sw}, sh = ${g.sh}, cols = ${g.cols}, ${delays(g.d)} },\n`;
    lua += '\t},\n}\n';
    const toc = `## Interface: ${INTERFACES}\n## Title: XP Atelier |cffb07dffMy Pictures|r\n## Notes: Your own pictures and GIFs for XP Atelier.\n## Version: 1\n\nLibrary.lua\n`;
    return [
      { name: LIBRARY_FOLDER + '.toc', data: enc.encode(toc) },
      { name: 'Library.lua', data: bin(lua) },
      { name: 'library.json', data: enc.encode(JSON.stringify(m)) },
    ];
  }

  /* ---------- Links ---------- */

  /** Turns common page links into direct file links. Returns null for anything that is not http(s). */
  function resolveUrl(text) {
    let u;
    try { u = new URL(String(text).trim()); } catch (e) { return null; }
    if (u.protocol === 'http:') u.protocol = 'https:';
    if (u.protocol !== 'https:' || u.username || u.password) return null;
    const host = u.hostname.toLowerCase().replace(/^www\./, '');
    let m;
    if (host === 'giphy.com' && (m = u.pathname.match(/^\/(?:gifs|stickers|clips|embed)\/(?:[^/]*-)?([A-Za-z0-9]{6,})(?:\/|$)/))) return `https://media.giphy.com/media/${m[1]}/giphy.gif`;
    if (/^(media\d*|i)\.giphy\.com$/.test(host) && (m = u.pathname.match(/\/([A-Za-z0-9]{6,})(?:\/[^/]*)?\.?[a-z0-9]*$/)) && /\/media\//.test(u.pathname)) {
      const id = u.pathname.split('/').filter((s) => /^[A-Za-z0-9]{6,}$/.test(s)).pop();
      if (id) return `https://media.giphy.com/media/${id}/giphy.gif`;
    }
    if (host === 'imgur.com' && (m = u.pathname.match(/^\/([A-Za-z0-9]{5,8})$/))) return `https://i.imgur.com/${m[1]}.gif`;
    if (host === 'i.imgur.com') u.pathname = u.pathname.replace(/\.(gifv|mp4)$/, '.gif');
    return u.href;
  }

  function nameFromUrl(href) {
    try {
      const parts = new URL(href).pathname.split('/').filter(Boolean).map(decodeURIComponent);
      const last = (parts.pop() || '').replace(/\.[a-z0-9]+$/i, '');
      return cleanName(/^(giphy|source|tenor|\d+w?)$/i.test(last) && parts.length ? 'GIF ' + parts.pop().slice(0, 8) : last.replace(/[-_]+/g, ' '));
    } catch (e) { return 'GIF'; }
  }

  return { LIMITS, LIBRARY_FOLDER, INTERFACES, isGif, parseGif, gifFrames, resize, fitSheet, sample, plan, buildSheet, bleed, encodeBlp, encodeTga, decodeBlp, crc32, zip, cleanName, makeId, readManifest, isConverterLink, libraryFiles, resolveUrl, nameFromUrl };
});
