/* Puts the converter page together, checks the package and writes dist/XPAtelier-<version>.zip */
'use strict';
const fs = require('fs'), path = require('path'), zlib = require('zlib');
const { zip, png } = require('./util.js'), { T } = require('./converter-texts.js');
const root = path.join(__dirname, '..'), addon = path.join(root, 'XPAtelier');
for (const k in { ...T.en, ...T.de }) if (!T.en[k] || !T.de[k]) throw new Error('converter text missing: ' + k);
const b = fs.readFileSync(path.join(addon, 'Media', 'logo.tga')), S = 128, px = new Uint8ClampedArray(S * S * 4);
for (let y = 0; y < S; y++) for (let x = 0; x < S; x++) { const s = 18 + ((S - 1 - y) * S + x) * 4, o = (y * S + x) * 4; px[o] = b[s + 2]; px[o + 1] = b[s + 1]; px[o + 2] = b[s]; px[o + 3] = b[s + 3]; }
const read = (f) => fs.readFileSync(path.join(__dirname, f), 'utf8');
let page = read('converter.html').replace('%LOGO%', () => 'data:image/png;base64,' + png(px, S, S).toString('base64'));
for (const [k, f] of [['%CORE%', 'converter-core.js'], ['%GLB%', 'converter-glb.js'], ['%TEXTS%', 'converter-texts.js']]) page = page.replace(k, () => read(f));
fs.mkdirSync(path.join(addon, 'Converter'), { recursive: true });
fs.writeFileSync(path.join(addon, 'Converter', 'XPAtelier-Converter.html'), page);

fs.copyFileSync(path.join(root, 'LICENSE'), path.join(addon, 'LICENSE.txt'));

const files = [], walk = (d) => { for (const e of fs.readdirSync(d, { withFileTypes: true })) { const p = path.join(d, e.name); if (e.isDirectory()) walk(p); else files.push(p); } };
walk(addon);
const allowed = /\.(lua|toc|tga|txt|html)$/; // no executables or scripts, as CurseForge requires
const odd = files.filter((f) => !allowed.test(f)); if (odd.length) throw new Error('not allowed in the package: ' + odd);
const toc = fs.readFileSync(path.join(addon, 'XPAtelier.toc'), 'utf8'), version = toc.match(/^## Version: (.+)$/m)[1].trim();
// Every change gets a new version, noted everywhere.
for (const [f, start] of [['CHANGELOG.txt', version], ['README.txt', 'XP Atelier ' + version]]) if (fs.readFileSync(path.join(addon, f), 'utf8').split(/\r?\n/)[0] !== start) throw new Error(f + ' does not start with ' + start);
for (const l of toc.split('\n').map((s) => s.trim()).filter((s) => s && s[0] !== '#')) if (!fs.existsSync(path.join(addon, l.replace(/\\/g, '/')))) throw new Error('missing ' + l);
const data = zip(files.map((f) => ({ name: path.relative(root, f).replace(/\\/g, '/'), data: new Uint8Array(fs.readFileSync(f)) })), (d) => new Uint8Array(zlib.deflateRawSync(d, { level: 9 })));
fs.mkdirSync(path.join(root, 'dist'), { recursive: true });
const out = path.join(root, 'dist', `XPAtelier-${version}.zip`); fs.writeFileSync(out, data);
console.log(out, files.length + ' files', (data.length / 1024).toFixed(0) + ' KB');
