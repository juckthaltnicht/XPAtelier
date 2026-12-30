/* Pictures of all pages. node dev/test/shots.js <folder> [locale] [page,page] */
'use strict';
const path = require('path'), { client, bytes, W, H } = require('./wow.js'), paint = require('./paint.js');
const out = process.argv[2], locale = process.argv[3] || 'deDE', only = process.argv[4] && process.argv[4].split(',');
// ADDONS=<AddOns folder>: also shows the pictures of GifStrike_Library and XPAtelier_Library there
const fs = require('fs'), w = client({ locale }), lua = (c) => w.lua(bytes('local _, ns = ... ' + c));
for (const l of process.env.ADDONS ? ['GifStrike_Library', 'XPAtelier_Library'] : []) { const f = path.join(process.env.ADDONS, l, 'Library.lua'); if (fs.existsSync(f)) w.lua(fs.readFileSync(f, 'latin1')); }
w.quests = [{ questID: 1, xp: 9000, done: true }, { questID: 2, xp: 5500, done: true }, { questID: 3, xp: 4000 }];
w.start(); w.wait(3); w.gain(1500); w.wait(2.5);
const shots = [];
for (const p of ['themes', 'shape', 'color', 'material', 'frame', 'figure', 'own', 'motion', 'text', 'share', 'gear', 'news']) {
  if (only && !only.includes(p)) continue;
  lua(`ns.UI.Open("${p}")`); w.wait(0.3); shots.push({ file: path.join(out, p + '.png'), ops: w.scene(), x: 200, y: 0, w: 966, h: 768 });
}
if (!only || only.includes('bars')) {
  lua('ns.UI.window:Hide() ns.Place(0, 0)');
  const n = w.lua(bytes('local _, ns = ... return #ns.THEMES'))[0];
  for (let i = 1; i <= n; i++) { lua(`ns.Design:UseTheme(ns.THEMES[${i}])`); w.wait(2); shots.push({ file: path.join(out, 'bar' + String(i).padStart(2, '0') + '.png'), ops: w.scene(), x: 250, y: 310, w: 866, h: 150 }); }
}
paint(shots).then(() => console.log(shots.length + ' pictures'));
