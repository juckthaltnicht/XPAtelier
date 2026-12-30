/* TGA, PNG and ZIP writers. */
'use strict';
const zlib = require('zlib');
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
function png(px, w, h) {
  const raw = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) Buffer.from(px.buffer, px.byteOffset + y * w * 4, w * 4).copy(raw, y * (w * 4 + 1) + 1);
  const chunk = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), o = Buffer.alloc(b.length + 8); o.writeUInt32BE(d.length, 0); b.copy(o, 4); o.writeUInt32BE(crc32(b), b.length + 4); return o; };
  const hd = Buffer.alloc(13); hd.writeUInt32BE(w, 0); hd.writeUInt32BE(h, 4); hd[8] = 8; hd[9] = 6;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', hd), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}
module.exports = { encodeTga, crc32, zip, png };
