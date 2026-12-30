/* Runs the real add-on files in the stand-in client. npm test */
'use strict';
const test = require('node:test'), assert = require('node:assert'), fs = require('fs'), path = require('path');
const { client, Lua, utf8, bytes, ADDON } = require('./wow.js'), { R } = Lua;
const lua = (w, c) => R.one(w.lua('local _, ns = ... ' + bytes(c)));
const up = (o = {}, before) => { const w = client(o); if (before) before(w); w.start(); w.wait(1); return w; };
const near = (a, b, d = 1.5) => assert.ok(Math.abs(a - b) <= d, `${a} is not near ${b}`);
const dump = (t) => (t instanceof Lua.Table ? '{' + [...t.m].map(([k, v]) => `[${typeof k === 'number' ? k : JSON.stringify(k)}]=${dump(v)}`).concat(Array.from({ length: t.n }, (_, i) => `[${i + 1}]=${dump(t.get(i + 1))}`)).join(',') + '}' : typeof t === 'string' ? JSON.stringify(t) : String(t));
const saved = (w) => ({ saved: dump(w.G.get('XPAtelierDB')), char: dump(w.G.get('XPAtelierCharDB')) });
const text = (w, id) => utf8(lua(w, `return ns.bar.texts.${id}:GetText()`)).replace(/\|cff.{6}|\|r/g, '');
const win = (w) => w.G.get('XPAtelierWindow'), shown = (w) => !!win(w) && w.visible(win(w));
const press = (w, t) => { const b = w.byText(win(w), t); assert.ok(b, 'no button ' + t); w.click(b); w.wait(0.1); };
const PAGES = ['themes', 'shape', 'color', 'material', 'frame', 'figure', 'own', 'motion', 'text', 'share', 'gear', 'news'];

test('shows what the screenshot shows, in German', () => {
  const w = up({ locale: 'deDE' }, (w) => { w.xp = { level: 40, xp: 86527, max: 90700, rested: 0, cap: 60 }; w.played = [9e5, 7 * 3600 + 14 * 60]; w.quests = [{ questID: 5, xp: 18049, done: true }, { questID: 6, xp: 5000 }, { isHeader: true, questID: 0 }]; });
  assert.equal(text(w, 'il'), 'Level 40'); assert.equal(text(w, 'ic'), '86.527 / 90.700 (4.173)'); assert.equal(text(w, 'ir'), '95.4% (115.3%)');
  assert.equal(text(w, 'tl'), 'Zeit auf diesem Level: 7h 14m'); assert.equal(text(w, 'tr'), 'Zeit in dieser Sitzung: < 1m'); assert.equal(text(w, 'br'), 'Abgeschlossen: 19.9% - Erholt: 0%');
  assert.equal(w.printed, 0, 'the played time is not written into the chat'); assert.ok(w.chat.events.has('TIME_PLAYED_MSG'), 'the chat listens again');
});

test('experience per hour, time to level, session', () => {
  const w = up(); w.wait(1800 - 1); w.gain(7300); w.wait(1);
  near(lua(w, 'return ns.Stats.data.rate'), 14600, 40); near(lua(w, 'return ns.Stats.data.eta'), (90700 - 59300) / 14600 * 3600, 60); assert.match(text(w, 'bl'), /^Leveling in: 2h [89]m \(14\.[56]K XP\/hour\)$/); assert.equal(text(w, 'tr'), 'Time this session: 30m');
  lua(w, 'ns.db.rateWindow = 15'); w.wait(1); near(lua(w, 'return ns.Stats.data.rate'), 29200, 60); w.wait(901); assert.equal(lua(w, 'return ns.Stats.data.rate'), 0);
});

test('a level-up counts the experience of both levels once', () => {
  const w = up(); w.wait(2); w.gain(40000); w.wait(3); assert.equal(lua(w, 'return ns.char.session.gained'), 40000); assert.equal(text(w, 'il'), 'Level 41'); assert.equal(text(w, 'tl'), 'Time this level: < 1m'); near(lua(w, 'return ns.bar.p'), 1300 / 93700, 0.002);
});

test('/reload keeps the session, a new login starts one', () => {
  const w = up(); w.gain(500); w.wait(60); const o = saved(w);
  const again = (login, more = '') => { const v = client(o); v.now = w.now + 5; v.fire('ADDON_LOADED', 'XPAtelier'); if (more) v.lua(more); v.fire('PLAYER_ENTERING_WORLD', login, !login); v.wait(1); return v; };
  assert.equal(lua(again(false), 'return ns.char.session.gained'), 500); assert.equal(lua(again(true), 'return ns.char.session.gained'), 0); assert.equal(lua(again(false, 'XPAtelierDB.resetReload = true'), 'return ns.char.session.gained'), 0);
});

test('hidden values of the client do not cause errors', () => { const w = up({}, (w) => { w.secret = true; }); w.fire('PLAYER_XP_UPDATE', 'player'); w.wait(2); assert.equal(text(w, 'ic'), ''); });

test('maximum level: hidden, unless wanted or the studio is open', () => {
  const w = up({}, (w) => { w.xp.level = 60; }); const bar = () => w.visible(lua(w, 'return ns.bar')); assert.ok(!bar()); lua(w, 'ns.UI.Open("gear")'); w.wait(0.2); assert.ok(bar()); win(w); lua(w, 'ns.UI.window:Hide()'); assert.ok(!bar()); lua(w, 'ns.db.atMax = true ns.UpdateSettings()'); assert.ok(bar());
});

test('window opens once after the installation, the news after an update, never in combat', () => {
  const w = client({ greet: true }); w.start(); w.wait(3); assert.ok(shown(w)); assert.equal(lua(w, 'return ns.UI.page'), 'themes');
  const v = client({ greet: true, ...saved(w) }); v.start(); v.wait(4); assert.ok(!shown(v), 'only once');
  const n = client({ greet: true, saved: '{ seen = "0.1" }' }); n.combat = true; n.start(); n.wait(6); assert.ok(!shown(n)); n.combat = false; n.wait(4); assert.equal(lua(n, 'return ns.UI.page'), 'news');
});

const LOCALES = ['deDE', 'frFR', 'esES', 'esMX', 'itIT', 'ptBR', 'ptPT', 'ruRU', 'koKR', 'zhCN', 'zhTW'];
for (const locale of ['enUS', ...LOCALES]) test(locale + ': every page opens, all texts fit', () => {
  const w = up({ locale }); lua(w, 'for i = 1, 3 do table.insert(ns.db.saved, { name = "A design with a fairly long name " .. i, design = ns.Design:Clean({}) }) end');
  for (const p of PAGES) { lua(w, `ns.UI.Open("${p}")`); w.wait(0.2); assert.deepEqual(w.overflow(win(w)), [], p); }
  lua(w, 'ns.Design:Apply({ figL = "a:cat", particle = "snow", classColor = true })'); for (const p of ['figure', 'motion', 'color']) { lua(w, `ns.UI.Open("${p}")`); w.wait(0.2); assert.deepEqual(w.overflow(win(w)), [], p); }
});

test('every button, switch, tile, slider and menu can be used', () => {
  const w = up(); let n = 0; const seen = new Set();
  for (const p of PAGES) {
    lua(w, `ns.UI.Open("${p}")`); w.wait(0.1); const list = []; w.each(win(w), (f) => { if ((f.kind === 'Button' || f.kind === 'Slider') && w.visible(f)) list.push(f); });
    for (const f of list) { if (seen.has(f)) continue; lua(w, `ns.UI.Open("${p}")`); if (!w.visible(f)) continue; seen.add(f); n++; if (f.kind === 'Slider') { w.slide(f, f.max, true); w.slide(f, f.min, true); } else { w.enter(f); w.click(f); w.leave(f); } lua(w, 'ns.UI.CloseMenu()'); w.wait(0.05); }
  }
  assert.ok(n > 150, 'only ' + n);
});

test('every look in every shape and size can be drawn and moves without errors', () => {
  const w = up(); const n = lua(w, 'return #ns.THEMES');
  for (let i = 1; i <= n; i++) { lua(w, `ns.Design:UseTheme(ns.THEMES[${i}])`); w.wait(0.6); lua(w, 'ns.bar:Gain(100) ns.bar:Burst()'); w.wait(1); w.scene(); }
  for (const s of ['square', 'round', 'cut', 'scoop', 'point']) for (const r of [0, 5, 35, 100]) for (const h of [6, 34, 80]) for (const b of [0, 8]) { lua(w, `ns.Design:Apply({ shape = "${s}", rounding = ${r}, height = ${h}, border = ${b}, orbit = 60, trail = 100, flicker = 80, questPulse = 50, glow = 9 })`); w.wait(0.1); w.scene(); }
  for (const list of ['BURSTS', 'MOVES', 'FIGURES', 'MODELS', 'PARTICLES', 'FILLS']) for (let i = 1; i <= lua(w, `return #ns.${list}`); i++) { lua(w, `local v = ns.${list}[${i}] ns.Design:Apply(({ BURSTS = { burst = v }, MOVES = { figLMove = v, figRMove = v }, FIGURES = { figL = "a:" .. v }, MODELS = { figR = "m:" .. v }, PARTICLES = { particle = v }, FILLS = { fill = v } }).${list}) ns.bar:Burst()`); w.wait(0.3); w.scene(); }
});

test('the light runs along the edge, and nothing runs after a figure stops', () => {
  const w = up(); lua(w, 'ns.Design:UseTheme(ns.THEMES[2])');
  for (const s of ['square', 'round', 'cut', 'scoop', 'point']) {
    lua(w, `ns.Design:Apply({ shape = "${s}", rounding = 100, width = 400, height = 40, border = 2, orbit = 100 })`); const seen = new Set();
    for (let i = 0; i < 12; i++) {
      w.wait(0.4); const ops = w.scene(), bg = ops.find((o) => Math.round(o.r[2]) === 400 && Math.round(o.r[3]) === 40), dots = ops.filter((o) => /fx.dot/.test(o.tex || '')); assert.equal(dots.length, 16, s);
      for (const o of dots) {
        const x = Math.abs(o.r[0] + o.r[2] / 2 - bg.r[0] - 200), y = Math.abs(o.r[1] + o.r[3] / 2 - bg.r[1] - 20), where = `${s} ${x} ${y}`; seen.add(Math.round(x)); assert.ok(x < 201.1 && y < 21.1, where);
        if (x < 180) assert.ok(y > 20.9, where); else if (s === 'round') assert.ok(Math.abs(Math.hypot(x - 181, y - 1) - 20) < 0.8, where);
      }
    }
    assert.ok(seen.size > 40, s);
  }
  lua(w, 'ns.Design:Apply({ orbit = 0, flow = 0, figL = "a:wolf", figLMove = "circle" })'); w.wait(1); assert.equal(lua(w, 'return ns.bar').scripts.OnUpdate.length, 1); lua(w, 'ns.Design:Set("figLMove", "none")'); w.wait(2);
  assert.equal((lua(w, 'return ns.bar').scripts.OnUpdate || []).length, 0);
});

test('themes and default values are valid', () => {
  const w = up(); assert.equal(lua(w, `local D, bad = ns.Design, "" for _, t in ipairs(ns.THEMES) do if not ns.L["THEME_" .. t.id] then bad = bad .. t.id end for k, v in pairs(t.look) do if D:Check(k, v) ~= v or D.schema[k].layout then bad = bad .. " " .. t.id .. "." .. k end end end
    for k, s in pairs(D.schema) do if D:Check(k, s.default) ~= s.default then bad = bad .. " " .. k end end for _, p in ipairs(ns.PALETTES) do for _, c in ipairs(p) do if not D:Check("fill1", c) then bad = bad .. " palette " .. c end end end return bad`), '');
});

test('a theme keeps size and texts; undo brings the old look back', () => {
  const w = up(); lua(w, 'ns.Design:Set("width", 500) ns.Design:Set("tl", "gained")'); const before = lua(w, 'return ns.Design:Export()'); lua(w, 'ns.Design:UseTheme(ns.THEMES[4])'); assert.equal(lua(w, 'return ns.Design.current.width'), 500); assert.equal(lua(w, 'return ns.Design.current.tl'), 'gained'); assert.equal(lua(w, 'return ns.Design.current.figL'), 'a:dragon');
  lua(w, 'ns.Design:Undo()'); assert.equal(lua(w, 'return ns.Design:Export()'), before);
});

test('share codes: there and back, and nothing harmful gets in', () => {
  const w = up(); lua(w, 'ns.Design:UseTheme(ns.THEMES[11]) ns.Design:Apply({ font = "lsm:My Font; x=1", shadowY = -7, figR = "m:4088", gainText = false })'); const code = lua(w, 'return ns.Design:Export()'); assert.match(code, /^XPA1:[\w=;.:%-]+$/);
  w.code = code; const v = up(); assert.equal(lua(v, `local t = ns.Design:Import(" ${code}\\n") ns.Design:Replace(t) return ns.Design:Export()`), code);
  for (const c of ['', 'hello', 'XPA2:width=5', 'XPA1:width', 'XPA1:' + 'a=1;'.repeat(2000)]) assert.equal(lua(v, `return ns.Design:Import(${JSON.stringify(c)})`), undefined, c.slice(0, 20));
  assert.equal(lua(v, `local t = ns.Design:Import("XPA1:width=99999;height=nan;fill1=zz;shape=evil;fill=..%5cx;figL=a:..;figR=m:0;font=evil;new=1;tl=%7cHx") return ns.Design:Export(t)`), 'XPA1:width=1600');
});

test('own design per character, saved data survives, broken data is repaired', () => {
  const w = up(); lua(w, 'ns.OwnDesign(true) ns.Design:Set("height", 20)'); w.wait(0.1); assert.equal(lua(w, 'return ns.db.design.height'), 34); const v = up(saved(w)); assert.equal(lua(v, 'return ns.bar.design.height'), 20); lua(v, 'ns.OwnDesign(false)'); v.wait(0.1); assert.equal(lua(v, 'return ns.bar.design.height'), 34);
  const b = up({ saved: '{ design = { width = "x", fill1 = 7, height = 1e9 }, pos = 5, saved = { 1, { name = "a" } }, locked = "no", rateWindow = {} }', char: '{ session = { start = 1 }, design = 3 }' }); assert.equal(lua(b, 'return ns.bar.design.height'), 80); assert.equal(lua(b, 'return #ns.db.saved'), 1); assert.equal(lua(b, 'return ns.db.locked'), true);
});

test('save, load and delete a design', () => {
  const w = up(); lua(w, 'ns.Design:UseTheme(ns.THEMES[8]) ns.UI.Open("share")'); w.wait(0.2); press(w, 'Save'); lua(w, 'ns.Design:UseTheme(ns.THEMES[2])'); w.wait(0.2); press(w, 'Load'); assert.equal(lua(w, 'return ns.Design.current.glow'), 18); assert.equal(lua(w, 'return ns.db.saved[1].name'), 'Name 1');
});

test('colour window: choosing, opacity stays, cancelling', () => {
  const w = up(); lua(w, 'ns.UI.PickColor("ff0000ff", function(c) ns.Design:Set("quest", c) end)'); w.picked = [0, 1, 0, 0.5]; R.call(w.pick.get('swatchFunc'), [], 'pick'); assert.equal(lua(w, 'return ns.Design.current.quest'), '00ff0080'); R.call(w.pick.get('cancelFunc'), [], 'pick'); assert.equal(lua(w, 'return ns.Design.current.quest'), 'ff0000ff');
});

test('locked: clicks go through, details stay; the bar of the game is left alone in combat', () => {
  const w = up(), bar = lua(w, 'return ns.bar'), game = w.G.get('StatusTrackingBarManager'); assert.equal(bar.mouse, false); assert.equal(bar.motion, true); lua(w, 'ns.UI.Open("gear")'); assert.equal(bar.mouse, true); lua(w, 'ns.UI.window:Hide()'); assert.equal(bar.mouse, false);
  assert.ok(!game.shown, 'hidden from the start'); lua(w, 'ns.db.hideGameBar = false ns.UpdateSettings()'); assert.ok(game.shown);
  w.combat = true; lua(w, 'ns.db.hideGameBar = true ns.UpdateSettings()'); assert.ok(game.shown); w.combat = false; w.fire('PLAYER_REGEN_ENABLED'); assert.ok(!game.shown); lua(w, 'ns.db.hideGameBar = false ns.UpdateSettings()'); assert.ok(game.shown);
  const old = up({}, (c) => c.lua('XPAtelierDB = { hideGame = false }')); assert.ok(!old.G.get('StatusTrackingBarManager').shown, 'the old default does not count as a choice'); const off = up({}, (c) => c.lua('XPAtelierDB = { hideGameBar = false }')); assert.ok(off.G.get('StatusTrackingBarManager').shown);
  w.enter(bar); assert.ok(w.tooltip.shown); w.leave(bar);
});

test('nothing runs while nothing moves', () => { const w = up(); lua(w, 'ns.Design:UseTheme(ns.THEMES[2])'); w.wait(2); const bar = lua(w, 'return ns.bar'); assert.equal((bar.scripts.OnUpdate || []).length, 0); w.gain(100); assert.equal(bar.scripts.OnUpdate.length, 1); w.wait(4); assert.equal((bar.scripts.OnUpdate || []).length, 0); });

test('translations: same keys, same placeholders, everything used exists', () => {
  const read = (l) => { const w = client({ locale: l }); return new Map([...w.get('L').m].map(([k, v]) => [k, v])); }, en = read('enUS');
  for (const l of LOCALES) { const de = read(l), file = { esMX: 'esES', ptPT: 'ptBR' }[l] || l; assert.deepEqual([...de.keys()].sort(), [...en.keys()].sort());
  const own = new Set(fs.readFileSync(path.join(ADDON, 'Locales/' + file + '.lua'), 'utf8').match(/\b[A-Z][A-Za-z0-9_]*(?= = ")/g)); for (const [k, v] of en) { assert.deepEqual((de.get(k).match(/%[ds]/g) || []), (v.match(/%[ds]/g) || []), k); if (!own.has(k)) assert.match(k, /^FONT_/, 'not translated: ' + l + ' ' + k); }
  assert.notEqual(de.get('PAGE_shape') + de.get('WIDTH'), en.get('PAGE_shape') + en.get('WIDTH'), l); const w = client({ locale: l }); w.lua(bytes('local _, ns = ... for _, e in ipairs(ns.News) do assert(ns.NewsLines(e) ~= e.enUS and #ns.NewsLines(e) == #e.enUS) end')); }
  const src = ['Core/Main', 'Core/Stats', 'UI/Guides', 'UI/Studio', 'UI/Bar'].map((f) => fs.readFileSync(path.join(ADDON, f + '.lua'), 'utf8')).join('\n'); for (const m of src.matchAll(/\bL\.([A-Za-z_0-9]+)/g)) assert.ok(en.has(m[1]), 'missing text ' + m[1]);
});

test('rules of Blizzard and CurseForge: readable, no chat, no adverts, no links, no protected actions', () => {
  const toc = fs.readFileSync(path.join(ADDON, 'XPAtelier.toc'), 'utf8'); assert.match(toc, /^## Interface: 16001/); const v = toc.match(/^## Version: (\S+)/m)[1];
  assert.equal(fs.readFileSync(path.join(ADDON, 'CHANGELOG.txt'), 'utf8').split(/\r?\n/)[0], v); assert.equal(fs.readFileSync(path.join(ADDON, 'README.txt'), 'utf8').split(/\r?\n/)[0], 'XP Atelier ' + v); const w = up(); assert.equal(lua(w, 'return ns.News[1].version'), v);
  const files = []; const walk = (d) => fs.readdirSync(d, { withFileTypes: true }).forEach((e) => (e.isDirectory() ? walk(path.join(d, e.name)) : files.push(path.join(d, e.name)))); walk(ADDON);
  for (const f of files) { assert.match(f, /\.(lua|toc|tga|txt|html)$/); if (!/\.lua$/.test(f)) continue; const s = fs.readFileSync(f, 'utf8').replace(/\bDATABASE = "https:\/\/www\.wowhead\.com\/forever\/([a-z]{2}\/)?npcs"/, ''); assert.doesNotMatch(s, /loadstring|RunScript|SendChatMessage|SendAddonMessage|https?:|donat|paypal|patreon|ko-fi|SecureAction|CastSpell/i, f); assert.ok(Math.max(...s.split('\n').map((l) => l.length)) < 2600, f); }
});

test('guide lines: snaps to the center, the edges and other frames, Shift moves freely', () => {
  const w = up({ saved: '{ design = { figRun = "none" }, pos = { x = -200, y = -200 } }' }), bar = lua(w, 'return ns.bar'), pos = () => [lua(w, 'return ns.db.pos.x'), lua(w, 'return ns.db.pos.y')];
  lua(w, 'PlayerFrame = CreateFrame("Frame", nil, UIParent) PlayerFrame:SetSize(200, 80) PlayerFrame:SetPoint("BOTTOMLEFT", 100, 500)');
  w.cursor = [500, 200]; w.run(bar, 'OnDragStart'); assert.deepEqual(pos(), [-200, -200], 'locked'); lua(w, 'ns.UI.Open("gear")'); w.wait(0.1); w.run(bar, 'OnDragStart'); assert.deepEqual(pos(), [-200, -200], 'does not jump when grabbed');
  const to = (x, y) => { w.cursor = [500 + x + 200, 200 + y + 200]; w.tick(0.05); return pos(); };
  assert.ok(win(w).alpha < 0.5); assert.deepEqual(to(5, -120), [0, -120]); assert.deepEqual(to(-6, 7), [0, 0]); assert.deepEqual(to(40, -150), [40, -150]);
  w.shift = true; assert.deepEqual(to(5, 3), [5, 3]); w.shift = false;
  assert.deepEqual(to(4000, -4000), [683 - 360, -(384 - 17)], 'stays on the screen'); assert.deepEqual(to(-219, 60), [100 + 360 - 683, 60], 'left edge of another frame'); assert.deepEqual(to(150, 153), [150, 540 - 384], 'middle of another frame');
  w.scene(); w.run(bar, 'OnDragStop'); assert.equal(win(w).alpha, 1); assert.equal(bar.strata, 'LOW'); const p = pos(); w.cursor = [0, 0]; w.wait(0.2); assert.deepEqual(pos(), p, 'let go');
  lua(w, 'ns.db.guides = false'); w.cursor = [500, 200]; w.run(bar, 'OnDragStart'); w.cursor = [500 - p[0] + 4, 200]; w.tick(0.05); assert.equal(pos()[0], 4); lua(w, 'ns.UI.window:Hide() ns.bar:Hide()'); assert.equal(lua(w, 'return ns.Guides.bar'), undefined);
});

const LIB = 'XPAtelierLibrary = { gifs = { { id = "cat", name = "Cat|r", file = "cat.blp", w = 100, h = 50, sw = 256, sh = 128, cols = 2, n = 3, d = { 100, 200, 100 } }, { id = "bad", file = "../x.blp", w = 1, h = 1, sw = 64, sh = 64, cols = 1, n = 1, d = 1 }, { id = "big", file = "a.blp", w = 100, h = 50, sw = 64, sh = 64, cols = 2, n = 3, d = 1 }, 5 } } GifStrikeLibrary = { converter = "file:///C:/Games/World%20of%20Warcraft/_forever_/Interface/AddOns/GifStrike/Converter/GifStrike-Converter.html", gifs = { { id = "cat", file = "cat.blp", w = 64, h = 64, sw = 64, sh = 64, cols = 1, n = 1, d = 100 } } }';
const withPictures = () => up({}, (w) => w.lua(LIB)), art = (w, key) => { let hit; w.each(lua(w, 'return ns.bar'), (r) => { if (r.kind === 'Texture' && r.shown && r.tex === key && w.visible(r)) (hit = hit || []).push(r); }); return hit || []; };
const CAT = 'Interface\\AddOns\\XPAtelier_Library\\cat.blp';

test('own pictures: only good entries, also from GifStrike, and the address of the converter', () => {
  const w = withPictures(); assert.equal(lua(w, 'local t = "" for _, g in ipairs(ns.Own.list) do t = t .. g.key .. "=" .. g.name .. " " end return t'), 'g:cat=Catr gs:cat=cat ');
  assert.equal(lua(w, 'return ns.Own.converter'), 'file:///C:/Games/World%20of%20Warcraft/_forever_/Interface/AddOns/XPAtelier/Converter/XPAtelier-Converter.html'); assert.equal(lua(up(), 'return ns.Own.converter'), undefined);
});

test('converter link: complete from the start, fits another folder, is remembered', () => {
  const END = '/_forever_/Interface/AddOns/XPAtelier/Converter/XPAtelier-Converter.html', w = up(), C = require('../converter-core.js'); lua(w, 'ns.UI.Open("own")'); w.wait(0.2);
  const fields = []; w.each(win(w), (f) => { if (f.kind === 'EditBox' && w.visible(f)) fields.push(f); }); const [link, e] = fields; assert.equal(fields.length, 2);
  assert.equal(link.text, 'file:///C:/Program%20Files%20(x86)/World%20of%20Warcraft' + END); assert.ok(C.isConverterLink(link.text));
  for (const p of ['D:\\My Games\\WoW', ' "D:\\My Games\\WoW\\" ', 'D:/My Games/WoW/_forever_', 'D:\\My Games\\WoW\\_forever_\\Interface\\AddOns\\XPAtelier', 'D:\\My Games\\WoW\\World of Warcraft Launcher.exe', 'file:///D:/My%20Games/WoW' + END]) {
    lua(w, 'ns.db.wowFolder = ""'); w.type(e, p); press(w, 'Use'); assert.equal(link.text, 'file:///D:/My%20Games/WoW' + END, p); assert.equal(lua(w, 'return ns.db.wowFolder'), 'D:\\My Games\\WoW'); }
  for (const p of ['', 'World of Warcraft', 'https://example.com/', 'D:\\a|b', 'C:']) { w.type(e, p); press(w, 'Use'); assert.equal(link.text, 'file:///D:/My%20Games/WoW' + END, p); assert.ok(w.byText(win(w), 'This is not a complete path. It starts with a drive, for example D:\\')); }
  assert.equal(lua(up(saved(w)), 'return ns.Own:Link()'), link.text); assert.equal(lua(up({ saved: '{ wowFolder = 5 }' }), 'return ns.Own:Link()'), 'file:///C:/Program%20Files%20(x86)/World%20of%20Warcraft' + END);
  assert.equal(lua(w, 'ns.db.wowFolder = "D:\\\\Spiele & Söhne #1\\\\100%" return ns.Own:Link()'), 'file:///D:/Spiele%20%26%20S%C3%B6hne%20%231/100%25' + END); assert.equal(lua(w, 'ns.db.wowFolder = "/Applications/World of Warcraft" return ns.Own:Link()'), 'file:///Applications/World%20of%20Warcraft' + END);
  lua(w, 'ns.db.wowFolder = "D:\\\\" ns.x = ns.Own:Link()'); assert.equal(lua(w, 'return ns.x'), 'file:///D:' + END);
  const o = withPictures(); assert.equal(lua(o, 'return ns.Own:Link()'), lua(o, 'return ns.Own.converter'));
});

test('own pictures as figure: plays, keeps its proportions, mirrors, and is missing without harm', () => {
  const w = withPictures(); lua(w, 'ns.Design:Apply({ figL = "g:cat", figLSize = 80, figLMove = "none" })'); w.wait(0.1); const [t] = art(w, CAT); assert.deepEqual([t.w, t.h], [80, 40]); const seen = new Set(); for (let i = 0; i < 20; i++) { w.tick(0.05); seen.add(t.tc.map((v) => v.toFixed(2)).join()); } assert.equal(seen.size, 3);
  lua(w, 'ns.Design:Set("figLFlip", true)'); w.wait(0.1); assert.ok(t.tc[0] > t.tc[1]); for (const m of ['bob', 'breathe', 'wiggle', 'spin', 'jump']) { lua(w, `ns.Design:Set("figLMove", "${m}")`); w.wait(3); } lua(w, 'ns.Design:Set("figL", "a:cat")'); w.wait(0.1); assert.deepEqual(t.tc, [0, 1, 0, 1]);
  const code = lua(w, 'ns.Design:Apply({ figL = "g:cat", fill = "g:cat" }) return ns.Design:Export()'), v = up(); lua(v, `ns.Design:Replace(ns.Design:Import("${code}"))`); v.wait(0.5); assert.equal(lua(v, 'return ns.Design.current.figL'), 'g:cat'); assert.equal(art(v, CAT).length, 0);
});

test('own pictures as fill: side by side, cut, stretched, only where there is experience', () => {
  const w = withPictures(); lua(w, 'ns.Design:Apply({ fill = "g:cat", width = 680, height = 34, flow = 0 })'); w.wait(0.1); let t = art(w, CAT); assert.equal(t.length, 10); assert.deepEqual([t[0].w, t[0].h, t[0].masks.length], [68, 34, 2]);
  lua(w, 'ns.Design:Set("flow", 100)'); w.wait(3); t = art(w, CAT); const r = t.map((x) => w.rect(x)), b = w.rect(lua(w, 'return ns.bar')); assert.ok(Math.min(...r.map((q) => q.l)) <= b.l && Math.max(...r.map((q) => q.r)) >= b.r, 'no gap');
  lua(w, 'ns.Design:Apply({ fillFit = "cover", fillPos = 0 })'); w.wait(0.1); [t] = art(w, CAT); assert.equal(art(w, CAT).length, 1); near(t.tc[3] - t.tc[2], 5 / 128, 0.01); lua(w, 'ns.Design:Set("fillFit", "stretch")'); w.wait(0.1); assert.equal(art(w, CAT)[0].w, 680);
  lua(w, 'ns.Design:Set("fill", "liquid")'); w.wait(0.1); assert.equal(art(w, CAT).length, 0);
});

test('page of the own pictures: choose, fill, remove, load again', () => {
  const w = withPictures(); lua(w, 'ns.UI.Open("own")'); w.wait(0.2); press(w, 'Catr'); assert.equal(lua(w, 'return ns.Design.current.figL'), 'g:cat'); press(w, 'Fill the bar'); press(w, 'cat'); assert.equal(lua(w, 'return ns.Design.current.fill'), 'gs:cat'); press(w, 'None'); assert.equal(lua(w, 'return ns.Design.current.fill'), 'smooth'); assert.equal(lua(w, 'return ns.Design.current.figL'), 'g:cat');
  press(w, 'Copy link'); assert.ok(w.focus && w.focus.text.startsWith('file:///C:')); press(w, 'Load again (/reload)'); assert.equal(w.reloads, 1);
});

test('3D figures: link of the database, number, display ID, target', () => {
  const w = up(); lua(w, 'ns.UI.Open("figure")'); w.wait(0.2); const fields = []; w.each(win(w), (f) => { if (f.kind === 'EditBox' && w.visible(f)) fields.push(f); }); assert.equal(fields[0].text, 'https://www.wowhead.com/forever/npcs'); const e = fields[1], fig = () => lua(w, 'return ns.Design.current.figL');
  w.type(e, 'https://www.wowhead.com/forever/de/npc=448/hogger'); press(w, 'Use'); assert.equal(fig(), 'c:448'); w.type(e, ' 384 '); press(w, 'It is a display ID'); assert.equal(fig(), 'm:384'); w.type(e, 'hogger'); press(w, 'Use'); assert.equal(fig(), 'm:384'); assert.ok(w.byText(win(w), 'There is no creature number in this text.'));
  press(w, 'Use my target'); assert.equal(fig(), 'm:384'); w.units.target = 'Player-1-AB'; press(w, 'Use my target'); assert.equal(fig(), 'm:384'); w.units.target = 'Creature-0-1-0-5-299-0000AA'; press(w, 'Use my target'); assert.equal(fig(), 'c:299'); let m; w.each(lua(w, 'return ns.bar'), (f) => { if (f.kind === 'PlayerModel') m = f; }); assert.equal(m.model, 'c299');
});

test('texts can be switched off and on one by one', () => {
  const w = up(), flip = (id, on) => { const ok = lua(w, `for _, i in ipairs(ns.INFOS) do if i[1] == "${id}" then return ns.Design:Show(i, ${on}) end end`); w.wait(0.1); return ok; };
  flip('quest', false); assert.equal(text(w, 'br'), 'Rested: 17.6%'); flip('rested', false); assert.equal(text(w, 'br'), ''); flip('quest', true); assert.equal(text(w, 'br'), 'Completed: 0%'); flip('rested', true); assert.equal(text(w, 'br'), 'Completed: 0% - Rested: 17.6%');
  flip('levelTime', false); assert.equal(text(w, 'tl'), ''); flip('rate', false); assert.match(text(w, 'bl'), /^Leveling in: [^(]+$/); flip('percent', false); assert.equal(text(w, 'ir'), '');
  flip('gained', true); assert.equal(text(w, 'tc'), 'Gained: 0 XP'); flip('gains', true); flip('left', true); assert.match(text(w, 'tl') + text(w, 'ir'), /38,700 XP left/);
  lua(w, 'ns.Design:Place("ic", "etaRate")'); w.wait(0.1); assert.match(text(w, 'ic'), /XP\/hour/);
});
