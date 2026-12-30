/* Turns a 3D model (binary glTF, .glb) into the pictures of one full turn. No dependencies.
 * read() works everywhere, turn() needs a browser with WebGL. */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.GLB = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';
  const isGlb = (b) => b.length > 20 && b[0] === 0x67 && b[1] === 0x6c && b[2] === 0x54 && b[3] === 0x46;
  const LIMIT = 3e6; // corners of triangles

  const ident = () => [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];
  const mul = (a, b) => { const o = new Array(16); for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) { let s = 0; for (let k = 0; k < 4; k++) s += a[k * 4 + r] * b[c * 4 + k]; o[c * 4 + r] = s; } return o; };
  function local(n) {
    if (n.matrix) return n.matrix;
    const [x, y, z, w] = n.rotation || [0, 0, 0, 1], [a, b, c] = n.scale || [1, 1, 1], t = n.translation || [0, 0, 0];
    return [(1 - 2 * (y * y + z * z)) * a, 2 * (x * y + z * w) * a, 2 * (x * z - y * w) * a, 0, 2 * (x * y - z * w) * b, (1 - 2 * (x * x + z * z)) * b, 2 * (y * z + x * w) * b, 0, 2 * (x * z + y * w) * c, 2 * (y * z - x * w) * c, (1 - 2 * (x * x + y * y)) * c, 0, t[0], t[1], t[2], 1];
  }
  const KINDS = { 5120: [1, 'getInt8', 127], 5121: [1, 'getUint8', 255], 5122: [2, 'getInt16', 32767], 5123: [2, 'getUint16', 65535], 5125: [4, 'getUint32', 4294967295], 5126: [4, 'getFloat32', 1] };
  const SIZE = { SCALAR: 1, VEC2: 2, VEC3: 3, VEC4: 4, MAT4: 16 };

  /** -> { parts: [{ pos, normal, uv, color, factor, image, mask, blend }], images: [{ data, type }], radius, low, high }: triangles, ready to draw */
  function read(b) {
    if (!isGlb(b)) throw new Error('type');
    const dv = new DataView(b.buffer, b.byteOffset, b.byteLength); let j, bin, p = 12;
    if (dv.getUint32(4, true) !== 2) throw new Error('broken');
    while (p + 8 <= b.length) { const n = dv.getUint32(p, true), kind = dv.getUint32(p + 4, true), part = b.subarray(p + 8, p + 8 + n); if (kind === 0x4e4f534a) j = JSON.parse(new TextDecoder().decode(part)); else if (kind === 0x004e4942 && !bin) bin = part; p += 8 + n; }
    if (!j || !bin) throw new Error('broken');
    if ((j.extensionsRequired || []).some((e) => /draco|meshopt/i.test(e))) throw new Error('packed');
    const view = (i) => { const v = j.bufferViews[i]; if (!v || v.buffer) throw new Error('broken'); return { at: v.byteOffset || 0, size: v.byteLength, stride: v.byteStride }; };
    const cache = new Map();
    function values(i) {
      if (cache.has(i)) return cache.get(i);
      const a = j.accessors[i], n = SIZE[a.type], [size, get, whole] = KINDS[a.componentType];
      if (a.count > LIMIT) throw new Error('big');
      if (a.sparse) throw new Error('packed');
      const out = new Float64Array(a.count * n);
      if (a.bufferView !== undefined) {
        const v = view(a.bufferView), d = new DataView(bin.buffer, bin.byteOffset, bin.byteLength), step = v.stride || size * n, start = v.at + (a.byteOffset || 0);
        for (let e = 0; e < a.count; e++) for (let c = 0; c < n; c++) { const x = d[get](start + e * step + c * size, true); out[e * n + c] = a.normalized && whole > 1 ? Math.max(-1, x / whole) : x; }
      }
      cache.set(i, out); return out;
    }

    const world = new Map(), order = [];
    const visit = (i, m, depth) => { if (depth > 200 || world.has(i)) return; const n = j.nodes[i], w = mul(m, local(n)); world.set(i, w); order.push(i); for (const c of n.children || []) visit(c, w, depth + 1); };
    const scene = (j.scenes || [])[j.scene || 0], child = new Set((j.nodes || []).flatMap((n) => n.children || []));
    for (const i of scene ? scene.nodes || [] : (j.nodes || []).map((_, i) => i).filter((i) => !child.has(i))) visit(i, ident(), 0);

    const parts = []; let total = 0, radius = 0, low = Infinity, high = -Infinity, x0 = Infinity, x1 = -Infinity, z0 = Infinity, z1 = -Infinity;
    for (const i of order) {
      const node = j.nodes[i]; if (node.mesh === undefined) continue;
      const skin = node.skin !== undefined && j.skins[node.skin], inverse = skin && skin.inverseBindMatrices !== undefined && values(skin.inverseBindMatrices);
      const joints = skin && skin.joints.map((k, n) => (inverse ? mul(world.get(k) || ident(), Array.from(inverse.subarray(n * 16, n * 16 + 16))) : world.get(k) || ident()));
      for (const pr of j.meshes[node.mesh].primitives) {
        if ((pr.mode === undefined ? 4 : pr.mode) !== 4 || pr.attributes.POSITION === undefined) continue; // triangles only
        const A = pr.attributes, get = (k) => (A[k] === undefined ? null : values(A[k])), P = get('POSITION'), N = get('NORMAL'), U = get('TEXCOORD_0'), C = get('COLOR_0'), J = joints && get('JOINTS_0'), V = joints && get('WEIGHTS_0');
        const count = P.length / 3, index = pr.indices === undefined ? null : values(pr.indices), n = Math.floor((index ? index.length : count) / 3) * 3; total += n; if (total > LIMIT) throw new Error('big');
        const cn = C ? C.length / count : 0, part = { pos: new Float32Array(n * 3), normal: new Float32Array(n * 3), uv: new Float32Array(n * 2), color: new Float32Array(n * 4).fill(1) }, m = world.get(i);
        for (let k = 0; k < n; k++) {
          const v = index ? index[k] : k; if (v >= count) throw new Error('broken');
          let M = m;
          if (J && V) { M = new Array(16).fill(0); let sum = 0; for (let q = 0; q < 4; q++) { const wt = V[v * 4 + q], bone = joints[J[v * 4 + q]]; if (!wt || !bone) continue; sum += wt; for (let e = 0; e < 16; e++) M[e] += bone[e] * wt; } if (!sum) M = m; }
          const x = P[v * 3], y = P[v * 3 + 1], z = P[v * 3 + 2], X = M[0] * x + M[4] * y + M[8] * z + M[12], Y = M[1] * x + M[5] * y + M[9] * z + M[13], Z = M[2] * x + M[6] * y + M[10] * z + M[14];
          part.pos.set([X, Y, Z], k * 3); x0 = Math.min(x0, X); x1 = Math.max(x1, X); z0 = Math.min(z0, Z); z1 = Math.max(z1, Z); low = Math.min(low, Y); high = Math.max(high, Y);
          if (N) { const a = N[v * 3], c = N[v * 3 + 1], d = N[v * 3 + 2]; part.normal.set([M[0] * a + M[4] * c + M[8] * d, M[1] * a + M[5] * c + M[9] * d, M[2] * a + M[6] * c + M[10] * d], k * 3); }
          if (U) part.uv.set([U[v * 2], U[v * 2 + 1]], k * 2);
          if (C) for (let q = 0; q < cn; q++) part.color[k * 4 + q] = C[v * cn + q];
        }
        if (!N) for (let k = 0; k < n; k += 3) { const q = part.pos, o = k * 3, a = [q[o + 3] - q[o], q[o + 4] - q[o + 1], q[o + 5] - q[o + 2]], c = [q[o + 6] - q[o], q[o + 7] - q[o + 1], q[o + 8] - q[o + 2]], f = [a[1] * c[2] - a[2] * c[1], a[2] * c[0] - a[0] * c[2], a[0] * c[1] - a[1] * c[0]]; for (let e = 0; e < 3; e++) part.normal.set(f, o + e * 3); }
        const mat = (j.materials || [])[pr.material] || {}, old = (mat.extensions || {}).KHR_materials_pbrSpecularGlossiness, pbr = mat.pbrMetallicRoughness || {}, map = (old && old.diffuseTexture) || pbr.baseColorTexture, tex = map && j.textures[map.index];
        part.factor = (old && old.diffuseFactor) || pbr.baseColorFactor || [1, 1, 1, 1];
        if (tex) part.image = tex.source !== undefined ? tex.source : ((tex.extensions || {}).EXT_texture_webp || {}).source;
        part.mask = mat.alphaMode === 'MASK' ? (mat.alphaCutoff === undefined ? 0.5 : mat.alphaCutoff) : 0; part.blend = mat.alphaMode === 'BLEND';
        if (n) parts.push(part);
      }
    }
    if (!parts.length || !(high >= low)) throw new Error('broken');
    // The model turns around its middle.
    const cx = (x0 + x1) / 2, cz = (z0 + z1) / 2;
    for (const q of parts) for (let k = 0; k < q.pos.length; k += 3) { q.pos[k] -= cx; q.pos[k + 2] -= cz; radius = Math.max(radius, Math.hypot(q.pos[k], q.pos[k + 2])); }
    const images = (j.images || []).map((im) => { if (im.bufferView === undefined) return null; const v = view(im.bufferView); return { data: bin.slice(v.at, v.at + v.size), type: im.mimeType || 'image/png' }; });
    return { parts, images, radius, low, high };
  }

  const VS = 'attribute vec3 p,n;attribute vec2 u;attribute vec4 c;uniform float a;uniform vec4 f;uniform vec2 s;varying vec3 N;varying vec2 U;varying vec4 K;void main(){float C=cos(a),S=sin(a);mat3 R=mat3(C,0.,-S,0.,1.,0.,S,0.,C);vec3 q=R*(p-vec3(0.,f.x,0.));float t=.2;mat3 T=mat3(1.,0.,0.,0.,cos(t),sin(t),0.,-sin(t),cos(t));q=T*q;N=T*(R*n);U=u;K=c;gl_Position=vec4(q.x/s.x,q.y/s.y,-q.z/f.y,1.);}';
  const FS = 'precision mediump float;uniform sampler2D t;uniform vec4 k;uniform float m;varying vec3 N;varying vec2 U;varying vec4 K;void main(){vec4 c=texture2D(t,U)*k*K;if(c.a<m)discard;vec3 n=normalize(N+vec3(0.,0.,1e-5));if(!gl_FrontFacing)n=-n;float l=.62+.45*max(0.,dot(n,normalize(vec3(-.4,.7,.7))))+.12*max(0.,dot(n,vec3(.8,0.,.3)));gl_FragColor=vec4(min(c.rgb*l,1.)*c.a,c.a);}';

  /** -> { w, h, delays, frames() }, like a GIF */
  async function turn(b, side, count = 40) {
    const M = read(b), tilt = 0.2, sx = M.radius * 1.03 || 1e-3, sy = ((M.high - M.low) / 2 * Math.cos(tilt) + M.radius * Math.sin(tilt)) * 1.03 || 1e-3, k = side / Math.max(sx, sy);
    const w = Math.max(8, Math.round(sx * k)), h = Math.max(8, Math.round(sy * k)), cv = new OffscreenCanvas(w * 2, h * 2), g = cv.getContext('webgl', { antialias: true, alpha: true, premultipliedAlpha: true, preserveDrawingBuffer: true });
    if (!g) throw new Error('webgl');
    const pr = g.createProgram(); for (const [type, src] of [[g.VERTEX_SHADER, VS], [g.FRAGMENT_SHADER, FS]]) { const s = g.createShader(type); g.shaderSource(s, src); g.compileShader(s); if (!g.getShaderParameter(s, g.COMPILE_STATUS)) throw new Error('webgl'); g.attachShader(pr, s); }
    g.linkProgram(pr); g.useProgram(pr);
    const loc = (n) => g.getUniformLocation(pr, n), texture = (src) => {
      const t = g.createTexture(); g.bindTexture(g.TEXTURE_2D, t);
      if (src) g.texImage2D(g.TEXTURE_2D, 0, g.RGBA, g.RGBA, g.UNSIGNED_BYTE, src); else g.texImage2D(g.TEXTURE_2D, 0, g.RGBA, 1, 1, 0, g.RGBA, g.UNSIGNED_BYTE, new Uint8Array([255, 255, 255, 255]));
      const two = src && (src.width & (src.width - 1)) === 0 && (src.height & (src.height - 1)) === 0, edge = two ? g.REPEAT : g.CLAMP_TO_EDGE;
      if (two) g.generateMipmap(g.TEXTURE_2D);
      g.texParameteri(g.TEXTURE_2D, g.TEXTURE_MIN_FILTER, two ? g.LINEAR_MIPMAP_LINEAR : g.LINEAR); g.texParameteri(g.TEXTURE_2D, g.TEXTURE_WRAP_S, edge); g.texParameteri(g.TEXTURE_2D, g.TEXTURE_WRAP_T, edge); return t;
    };
    const white = texture(), maps = new Map();
    for (const q of M.parts) {
      if (q.image !== undefined && M.images[q.image] && !maps.has(q.image)) {
        const im = M.images[q.image], full = await createImageBitmap(new Blob([im.data], { type: im.type }), { premultiplyAlpha: 'none' }), max = 2048;
        // Power-of-two size, so that textures can repeat
        const p2 = (v) => Math.min(max, 2 ** Math.round(Math.log2(v))), c = new OffscreenCanvas(p2(full.width), p2(full.height)); c.getContext('2d').drawImage(full, 0, 0, c.width, c.height); maps.set(q.image, texture(c));
      }
      q.buffers = [['p', q.pos, 3], ['n', q.normal, 3], ['u', q.uv, 2], ['c', q.color, 4]].map(([n, data, size]) => { const at = g.getAttribLocation(pr, n), buf = g.createBuffer(); g.bindBuffer(g.ARRAY_BUFFER, buf); g.bufferData(g.ARRAY_BUFFER, data, g.STATIC_DRAW); return [at, buf, size]; });
    }
    g.viewport(0, 0, w * 2, h * 2); g.enable(g.DEPTH_TEST); g.blendFunc(g.ONE, g.ONE_MINUS_SRC_ALPHA); g.clearColor(0, 0, 0, 0);
    g.uniform4f(loc('f'), (M.low + M.high) / 2, (sx + sy) * 2, 0, 0); g.uniform2f(loc('s'), sx, sy);
    const small = new OffscreenCanvas(w, h).getContext('2d', { willReadFrequently: true }), frames = [], parts = [...M.parts].sort((a, c) => a.blend - c.blend);
    for (let i = 0; i < count; i++) {
      g.clear(g.COLOR_BUFFER_BIT | g.DEPTH_BUFFER_BIT); g.uniform1f(loc('a'), (i / count) * 2 * Math.PI);
      for (const q of parts) {
        if (q.blend) g.enable(g.BLEND); else g.disable(g.BLEND);
        g.depthMask(!q.blend); g.uniform4fv(loc('k'), q.blend || q.mask ? q.factor : [...q.factor.slice(0, 3), 1]); g.uniform1f(loc('m'), q.mask || (q.blend ? 0.01 : 0)); g.bindTexture(g.TEXTURE_2D, maps.get(q.image) || white);
        for (const [at, buf, size] of q.buffers) if (at >= 0) { g.bindBuffer(g.ARRAY_BUFFER, buf); g.enableVertexAttribArray(at); g.vertexAttribPointer(at, size, g.FLOAT, false, 0, 0); }
        g.drawArrays(g.TRIANGLES, 0, q.pos.length / 3);
      }
      g.depthMask(true);
      small.clearRect(0, 0, w, h); small.drawImage(cv, 0, 0, w, h); frames.push(small.getImageData(0, 0, w, h).data);
    }
    const lose = g.getExtension('WEBGL_lose_context'); if (lose) lose.loseContext();
    return { w, h, delays: new Array(count).fill(75), frames: () => frames };
  }
  return { isGlb, read, turn };
});
