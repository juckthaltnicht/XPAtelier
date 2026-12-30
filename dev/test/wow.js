/* A stand-in for the WoW client: frames, anchors, events, secret values, and a renderer to HTML. */
'use strict';
const fs = require('fs'), path = require('path');
const Lua = require('./lua.js');
const { R, Table, Secret } = Lua;
const ADDON = path.join(__dirname, '..', '..', 'XPAtelier');
const utf8 = (s) => Buffer.from(s, 'latin1').toString('utf8'), bytes = (s) => Buffer.from(s, 'utf8').toString('latin1');
const STRATA = ['BACKGROUND', 'LOW', 'MEDIUM', 'HIGH', 'DIALOG', 'FULLSCREEN', 'FULLSCREEN_DIALOG', 'TOOLTIP'];
const LAYERS = ['BACKGROUND', 'BORDER', 'ARTWORK', 'OVERLAY'];
const W = 1366, H = 768;

function client(opts = {}) {
  const G = Lua.create(), log = [], used = new Set(), methodsUsed = new Set();
  const w = { G, log, used, methodsUsed, now: 100, frames: [], sounds: [], timers: [], cursor: [0, 0], instance: [false, 'none'], units: { player: 'Player-1-AAAA', pet: 'Pet-1' }, dead: false, canAttack: true, missing: new Set(), textures: 0,
    members: [], raid: false, leader: false, loot: { method: 0, threshold: 2, master: '' }, offered: [0, 1, 2, 3, 4], calls: [], needsClick: false, refuse: false };
  const F = new Table(), meta = new Table(); // one method table for everything
  meta.set('__index', (o, k) => { const v = F.get(k); if (v && typeof k === 'string') methodsUsed.add(k); return [v]; });
  const def = (o) => { for (const k in o) F.set(k, o[k]); };
  const bad = (m) => { throw new Lua.LuaError(m); };
  const isnum = (v, n) => { if (typeof v !== 'number' || v !== v) bad(`bad argument to '${n}' (number expected, got ${v === undefined ? 'nil' : typeof v})`); return v; };
  const POINTS = new Set(['TOP', 'BOTTOM', 'LEFT', 'RIGHT', 'CENTER', 'TOPLEFT', 'TOPRIGHT', 'BOTTOMLEFT', 'BOTTOMRIGHT']);

  function region(kind, parent) {
    const t = new Table(); t.mt = meta;
    Object.assign(t, { kind, parent, shown: true, alpha: 1, pts: new Map(), w: 0, h: 0, scripts: {}, kids: [], regions: [], color: [1, 1, 1, 1], tc: [0, 1, 0, 1], events: new Set() });
    if (parent) (kind === 'Texture' || kind === 'Mask' || kind === 'FontString' ? parent.regions : parent.kids).push(t);
    if (kind !== 'Texture' && kind !== 'Mask' && kind !== 'FontString') { t.strata = parent ? null : 'MEDIUM'; t.level = parent && parent.level !== undefined ? parent.level + 1 : 0; w.frames.push(t); }
    if (kind === 'FontString') { t.text = ''; t.font = null; t.just = 'CENTER'; t.wrap = true; }
    if (kind === 'EditBox') { t.text = ''; }
    if (kind === 'Slider') { t.min = 0; t.max = 0; t.val = 0; t.orient = 'VERTICAL'; }
    return t;
  }
  const visible = (f) => { for (; f; f = f.parent) if (!f.shown) return false; return true; };
  const run = (f, s, ...a) => { for (const h of f.scripts[s] || []) R.call(h, [f, ...a], s); };
  const cascade = (f, s) => { run(f, s); for (const k of f.kids) if (k.shown) cascade(k, s); };
  const setShown = (f, v) => { if (f.shown === v) return; const pv = !f.parent || visible(f.parent); if (v) { f.shown = true; if (pv && f.kids) cascade(f, 'OnShow'); } else { f.shown = false; if (pv && f.kids) cascade(f, 'OnHide'); } };

  // Layout: solve left/right/top/bottom from the anchors.
  function rect(f) {
    if (f === UIParent) return { l: 0, r: W, b: 0, t: H };
    if (w.cache && w.cache.has(f)) { const c = w.cache.get(f); if (c === 0) bad('anchor cycle'); return c; }
    if (w.cache) w.cache.set(f, 0);
    let l, r, t, b, cx, cy;
    for (const [p, rel, rp, x, y] of f.pts.values()) {
      const q = rect(rel); if (!q) { if (w.cache) w.cache.set(f, null); return null; } const X = /LEFT/.test(rp) ? q.l : /RIGHT/.test(rp) ? q.r : (q.l + q.r) / 2, Yy = /TOP/.test(rp) ? q.t : /BOTTOM/.test(rp) ? q.b : (q.t + q.b) / 2;
      if (/LEFT/.test(p)) l = X + x; else if (/RIGHT/.test(p)) r = X + x; else cx = X + x;
      if (/TOP/.test(p)) t = Yy + y; else if (/BOTTOM/.test(p)) b = Yy + y; else cy = Yy + y;
    }
    const ys = [...f.pts.values()].filter((q) => /^(LEFT|RIGHT|CENTER)$/.test(q[0])).map((q) => { const z = rect(q[1]); return z && (/TOP/.test(q[2]) ? z.t : /BOTTOM/.test(q[2]) ? z.b : (z.t + z.b) / 2) + q[4]; });
    if (ys.length && (t !== undefined || b !== undefined || Math.max(...ys) - Math.min(...ys) > 0.6)) bad(`conflicting vertical anchors: ${f.kind} "${f.text || ''}" ${[...f.pts.keys()]}`);
    let fw = f.w, fh = f.h;
    if (f.kind === 'FontString') { const avail = fw || (l !== undefined && r !== undefined ? r - l : 0); const m = measure(f, avail); if (!fw) fw = avail || m.w; if (!fh) fh = m.h; }
    if (f.kind === 'EditBox' && f.multi) fh = measure(f, fw - 2 * (f.inset || 0)).h + 2 * (f.insetTop || 0); // grows with its text
    if (l === undefined && r === undefined) { if (cx === undefined) { if (w.cache) w.cache.set(f, null); return null; } l = cx - fw / 2; r = cx + fw / 2; } else if (l === undefined) l = cx !== undefined ? 2 * cx - r : r - fw; else if (r === undefined) r = cx !== undefined ? 2 * cx - l : l + fw;
    if (t === undefined && b === undefined) { t = cy + fh / 2; b = cy - fh / 2; } else if (t === undefined) t = b + fh; else if (b === undefined) b = t - fh;
    const sc = f.parent && f.parent.scrollChild === f ? f.parent.scroll || 0 : 0;
    const o = { l, r, t: t + sc, b: b + sc }; if (w.cache) w.cache.set(f, o); return o;
  }
  const withRects = (fn) => { w.cache = new Map(); try { return fn(); } finally { w.cache = null; } };
  w.rect = (f) => withRects(() => rect(f));
  const strip = (s) => utf8(s).replace(/\|c[0-9a-fA-F]{8}|\|r/g, '');
  const charW = (c, s) => (c.codePointAt(0) > 0x2e80 ? s : /[MWmw@%]/.test(c) ? s * 0.82 : /[ilI.,:;'|!]/.test(c) ? s * 0.28 : /[A-ZА-Я]/.test(c) ? s * 0.66 : s * 0.53) * (+process.env.WIDE || 1);
  function measure(f, avail) {
    const s = f.font ? f.font[1] : 12, lines = []; const width = (x) => [...x].reduce((a, c) => a + charW(c, s), 0);
    for (const para of strip(f.text).split('\n')) {
      if (!avail || !f.wrap) { lines.push(width(para)); continue; }
      let cur = 0; for (const word of para.match(/[\u2e80-\uffff]|[^\s\u2e80-\uffff]+\s*/g) || ['']) { const n = width(word), nt = width(word.trimEnd()); if (cur && cur + nt > avail) { lines.push(cur); cur = 0; } cur += n; } lines.push(cur);
    }
    f.lines = lines.length; f.need = Math.max(...lines); const n = Math.min(lines.length, f.maxLines || 99); f.cut = lines.length > n;
    return { w: Math.max(...lines), h: n * s * 1.2 };
  }

  const need = (a, n, name) => { if (a.length < n) bad(`${name}: too few arguments`); };
  def({
    CreateTexture(f, n, layer, tpl, sub) { const t = region('Texture', f); t.layer = layer || 'ARTWORK'; if (!LAYERS.includes(t.layer)) bad('bad layer ' + layer); t.sub = sub || 0; if (t.sub < -8 || t.sub > 7) bad('bad sublevel'); return [t]; },
    CreateFontString(f, n, layer) { const t = region('FontString', f); t.layer = layer || 'ARTWORK'; t.sub = 0; return [t]; },
    SetPoint(f, p, a, b, c, d) {
      if (!POINTS.has(p)) bad(`SetPoint: invalid point ${p}`); let rel = f.parent, rp = p, x = 0, y = 0;
      if (a instanceof Table) { rel = a; if (typeof b === 'string') { rp = b; x = c || 0; y = d || 0; } else { x = b || 0; y = c || 0; } } else if (a !== undefined) { x = isnum(a, 'SetPoint'); y = isnum(b, 'SetPoint'); }
      if (!POINTS.has(rp)) bad('SetPoint: invalid relative point'); if (rel === f) bad('cannot anchor to itself'); f.pts.set(p, [p, rel, rp, isnum(x, 'SetPoint'), isnum(y, 'SetPoint')]);
      return [];
    },
    SetAllPoints(f, rel) { rel = rel || f.parent; f.pts.clear(); f.pts.set('TOPLEFT', ['TOPLEFT', rel, 'TOPLEFT', 0, 0]); f.pts.set('BOTTOMRIGHT', ['BOTTOMRIGHT', rel, 'BOTTOMRIGHT', 0, 0]); },
    ClearAllPoints(f) { f.pts.clear(); },
    SetSize(f, a, b) { f.w = isnum(a, 'SetSize'); f.h = isnum(b, 'SetSize'); }, SetWidth(f, a) { f.w = isnum(a, 'SetWidth'); }, SetHeight(f, a) { f.h = isnum(a, 'SetHeight'); },
    GetWidth: (f) => { if (f.w) return [f.w]; const r = w.rect(f); return [r ? r.r - r.l : 0]; }, GetHeight: (f) => { if (f.h && !f.multi) return [f.h]; const r = w.rect(f); return [r ? r.t - r.b : 0]; },
    GetCenter: (f) => { const r = w.rect(f); return [(r.l + r.r) / 2, (r.t + r.b) / 2]; }, GetEffectiveScale: () => [1],
    Show(f) { setShown(f, true); }, Hide(f) { setShown(f, false); }, SetShown(f, v) { setShown(f, v !== undefined && v !== false); }, IsShown: (f) => [f.shown], IsVisible: (f) => [visible(f)],
    SetAlpha(f, a) { f.alpha = isnum(a, 'SetAlpha'); if (a < 0 || a > 1.0001) bad('SetAlpha out of range ' + a); },
    SetScript(f, s, h) { if (h !== undefined && typeof h !== 'function') bad('SetScript: bad handler for ' + s); f.scripts[s] = h ? [h] : []; }, HookScript(f, s, h) { (f.scripts[s] = f.scripts[s] || []).push(h); },
    SetFrameStrata(f, s) { if (!STRATA.includes(s)) bad('bad strata ' + s); f.strata = s; }, SetFrameLevel(f, l) { const d = l - f.level; const go = (x) => { x.level += d; x.kids.forEach(go); }; go(f); }, GetFrameLevel: (f) => [f.level],
    CreateMaskTexture(f) { const t = region('Mask', f); t.layer = 'BACKGROUND'; t.sub = 0; return [t]; }, AddMaskTexture(f, m) { if (f.kind !== 'Texture' || !(m instanceof Table) || m.kind !== 'Mask') bad('AddMaskTexture: bad mask'); f.masks = f.masks || []; f.masks.push(m); if (f.masks.length > 3) bad('too many masks'); },
    SetGradient(f, o, a, b) { if (o !== 'HORIZONTAL' && o !== 'VERTICAL') bad('SetGradient: bad orientation'); const c = (x) => ['r', 'g', 'b', 'a'].map((k) => isnum(x.get(k), 'SetGradient')); f.color = c(a); f.color2 = c(b); }, SetRotation(f, v) { f.rot = isnum(v, 'SetRotation'); },
    GetPoint: (f, n) => [...f.pts.values()][(n || 1) - 1], SetShadowColor() {}, SetMouseMotionEnabled(f, v) { f.motion = v; }, IsEventRegistered: (f, e) => [f.events.has(e)],
    SetDisplayInfo(f, id) { if (f.kind !== 'PlayerModel') bad('not a model'); f.model = isnum(id, 'SetDisplayInfo'); }, SetCreature(f, id) { f.model = 'c' + isnum(id, 'SetCreature'); }, SetUnit(f, u) { f.model = u; }, SetFacing(f, v) { isnum(v, 'SetFacing'); }, AddDoubleLine(f, a, b) { f.lines_.push(a + ': ' + b); },
    SetClipsChildren(f, v) { f.clips = v; }, EnableMouse(f, v) { f.mouse = f.motion = !!v; }, EnableMouseWheel() {}, SetMovable() {}, SetClampedToScreen() {}, SetToplevel() {}, StartMoving() {}, StopMovingOrSizing() {}, RegisterForDrag() {}, RegisterForClicks() {},
    RegisterEvent(f, e) { if (typeof e !== 'string' || !w.validEvents(e)) bad(`Attempt to register unknown event "${e}"`); f.events.add(e); return [true]; },
    RegisterUnitEvent(f, e, ...u) { if (!w.validEvents(e)) bad('unknown event ' + e); if (!u.length || u.some((x) => typeof x !== 'string')) bad('RegisterUnitEvent: bad unit'); f.events.add(e); (f.unitEvents = f.unitEvents || {})[e] = u; return [true]; },
    UnregisterEvent(f, e) { f.events.delete(e); },
    SetTexture(f, p, hw, vw) { f.wrap = hw || 'CLAMP'; if (p !== undefined && typeof p !== 'string' && typeof p !== 'number') bad('SetTexture: bad argument'); f.tex = p; f.solid = false; if (p === undefined) return [true]; const file = p.replace(/^Interface\\AddOns\\XPAtelier\\/, '').replace(/\\/g, '/'); if (/^Interface/.test(file)) return [!w.missing.has(p)]; if (!fs.existsSync(path.join(ADDON, /\.tga$/.test(file) ? file : file + '.tga'))) bad('missing texture file ' + p); return [true]; },
    SetColorTexture(f, r, g, b, a = 1) { [r, g, b].forEach((v) => isnum(v, 'SetColorTexture')); f.solid = true; f.color = [r, g, b, a]; f.color2 = null; }, SetVertexColor(f, r, g, b, a = 1) { [r, g, b].forEach((v) => isnum(v, 'SetVertexColor')); f.color = [r, g, b, a]; },
    SetTexCoord(f, l, r, t, b) { [l, r, t, b].forEach((v) => { if ((isnum(v, 'SetTexCoord') < 0 || v > 1) && f.wrap !== 'REPEAT') bad('texcoord out of range ' + v); }); f.tc = [l, r, t, b]; }, SetBlendMode(f, m) { f.blend = m; }, SetTextureSliceMargins(f, ...m) { need(m, 4, 'SetTextureSliceMargins'); f.slice = m[0]; },
    SetFontObject(f) { f.font = ['Fonts\\FRIZQT__.TTF', 12]; }, GetFont: (f) => (f.font ? [...f.font, ''] : [undefined]), SetFont(f, p, s, fl) { if (!p || typeof fl !== 'string') bad('SetFont: bad arguments'); f.font = [p, isnum(s, 'SetFont')]; f.flags = fl; return [true]; },
    SetText(f, t) { if (f === GameTooltip) { f.lines_ = [t]; return; } if (f.kind === 'FontString' && !f.font) bad('SetText(): Font not set'); if (t !== undefined && typeof t !== 'string' && typeof t !== 'number') bad('SetText: bad argument'); t = t === undefined ? '' : Lua.tostr(t); const ch = f.text !== t; f.text = t; if (f.kind === 'EditBox' && ch) run(f, 'OnTextChanged', false); },
    GetText: (f) => [f.text], SetTextColor(f, r, g, b, a = 1) { f.color = [r, g, b, a]; }, SetJustifyH(f, j) { f.just = j; }, SetShadowOffset() {}, SetWordWrap(f, v) { f.wrap = v; }, SetMaxLines(f, n) { f.maxLines = n; }, GetStringWidth: (f) => [measure(f, 0).w], GetUnboundedStringWidth: (f) => [measure(f, 0).w], GetStringHeight: (f) => [measure(f, f.wrap ? f.w || 0 : 0).h],
    SetAutoFocus() {}, SetMultiLine(f, v) { f.multi = v; }, SetScale(f, s) { f.scale = isnum(s, 'SetScale'); if (s <= 0) bad('bad scale'); }, GetLeft: (f) => { const r = w.rect(f); return [r ? r.l : undefined]; }, GetRight: (f) => { const r = w.rect(f); return [r ? r.r : undefined]; }, GetBottom: (f) => { const r = w.rect(f); return [r ? r.b : undefined]; }, GetTop: (f) => { const r = w.rect(f); return [r ? r.t : undefined]; }, SetTextInsets(f, l, r, t) { f.inset = l; f.insetTop = t; }, SetMaxLetters() {}, SetCursorPosition() {}, HighlightText() {}, HasFocus: (f) => [w.focus === f],
    SetFocus(f) { if (w.focus === f) return; if (w.focus) { const o = w.focus; w.focus = null; run(o, 'OnEditFocusLost'); } w.focus = f; run(f, 'OnEditFocusGained'); },
    ClearFocus(f) { if (w.focus === f) { w.focus = null; run(f, 'OnEditFocusLost'); } },
    SetOrientation(f, o) { f.orient = o; }, SetMinMaxValues(f, a, b) { f.min = isnum(a, 'SetMinMaxValues'); f.max = isnum(b, 'SetMinMaxValues'); if (f.val < a) w.slide(f, a, false); if (f.val > b) w.slide(f, b, false); }, SetValueStep(f, s) { f.step = s; }, SetObeyStepOnDrag() {}, SetValue(f, v) { w.slide(f, isnum(v, 'SetValue'), false); }, GetValue: (f) => [f.val],
    SetThumbTexture(f, t) { f.thumb = t; w.place(f); }, SetScrollChild(f, c) { f.scrollChild = c; if (!c.pts.size) c.pts.set('TOPLEFT', ['TOPLEFT', f, 'TOPLEFT', 0, 0]); }, GetVerticalScroll: (f) => [f.scroll || 0], SetVerticalScroll(f, v) { f.scroll = isnum(v, 'SetVerticalScroll'); },
    SetOwner(f, o) { if (!(o instanceof Table)) bad('SetOwner: bad owner'); f.owner = o; }, AddLine(f, t) { f.lines_.push(t); },
  });
  w.place = (f) => { if (!f.thumb) return; const p = f.max > f.min ? (f.val - f.min) / (f.max - f.min) : 0, r = w.rect(f); if (!r) return; f.thumb.pts.clear(); if (f.orient === 'HORIZONTAL') f.thumb.pts.set('CENTER', ['CENTER', f, 'LEFT', f.thumb.w / 2 + p * (r.r - r.l - f.thumb.w), 0]); else f.thumb.pts.set('CENTER', ['CENTER', f, 'TOP', 0, -(f.thumb.h / 2 + p * (r.t - r.b - f.thumb.h))]); };
  w.slide = (f, v, user) => { v = Math.max(f.min, Math.min(f.max, v)); const ch = v !== f.val; f.val = v; w.place(f); if (ch) run(f, 'OnValueChanged', v, user); };
  w.validEvents = opts.validEvents || (() => true);

  const UIParent = region('Frame'); UIParent.w = W; UIParent.h = H;
  const Minimap = region('Frame', UIParent); Minimap.w = Minimap.h = 140; Minimap.pts.set('TOPRIGHT', ['TOPRIGHT', UIParent, 'TOPRIGHT', -20, -20]);
  const GameTooltip = region('Frame', UIParent); GameTooltip.shown = false; GameTooltip.lines_ = [];
  const g = (o) => { for (const k in o) G.set(k, o[k]); }, T = (o) => { const t = new Table(); for (const k in o) t.set(/^\d+$/.test(k) ? +k : k, o[k]); return t; };
  g({
    UIParent, Minimap, GameTooltip, GameFontNormal: region('Font'), STANDARD_TEXT_FONT: 'Fonts\\FRIZQT__.TTF', UISpecialFrames: T({}), SlashCmdList: T({}),
    CreateFrame(kind, name, parent) { if (!['Frame', 'Button', 'EditBox', 'Slider', 'ScrollFrame', 'PlayerModel'].includes(kind)) bad('unknown frame type ' + kind); const f = region(kind, parent); if (name) G.set(name, f); return [f]; },
    GetLocale: () => [opts.locale || 'enUS'], GetTime: () => [w.now], GetCursorPosition: () => w.cursor, IsInGroup: () => [w.members.length > 0], IsInInstance: () => w.instance,
    UnitGUID: (u) => [w.units[u]], UnitIsDeadOrGhost: () => [w.dead], InCombatLockdown: () => [!!w.combat], UnitCanAttack: () => [w.canAttack],
    PlaySound(id, ch) { if (typeof id !== 'number') bad('PlaySound: bad id'); w.sounds.push([id, ch]); },
    SOUNDKIT: T({ IG_MAINMENU_OPTION_CHECKBOX_ON: 856 }),
    C_AddOns: T({ GetAddOnMetadata: (a, k) => [k === 'Version' ? fs.readFileSync(path.join(ADDON, 'XPAtelier.toc'), 'utf8').match(/^## Version: (\S+)/m)[1] : undefined] }), C_Timer: T({ After: (s, f) => { w.timers.push([w.now + s, f]); }, NewTicker: (s, f) => { const go = () => { w.timers.push([w.now + s, go]); return R.call(f, [], 'ticker'); }; w.timers.push([w.now + s, go]); } }),
    hooksecurefunc(t, k, f) { if (typeof t === 'string') bad('hooksecurefunc: only tables here'); const old = t.get(k); if (typeof old !== 'function') bad('hooksecurefunc: ' + k + ' is not a function'); t.set(k, (...a) => { const r = R.call(old, a, k); R.call(f, a, k); return r; }); },
    print: (...a) => { log.push(a.map(Lua.tostr).join(' ')); },
  });
  Object.assign(w, opts.globals ? (g(opts.globals), {}) : {});
  /* Experience, quests, played time */
  w.xp = { level: 40, xp: 52000, max: 90700, rested: 16000, cap: 60, off: false }; w.quests = []; w.played = [812000, 26040]; w.asked = 0; w.server = 1.8e9; w.printed = 0;
  const hide = (v) => (w.secret ? new Secret(v) : v);
  const chat = region('Frame', UIParent); chat.events.add('TIME_PLAYED_MSG'); chat.scripts.OnEvent = [() => { w.printed++; return []; }]; w.chat = chat;
  g({
    ReloadUI() { w.reloads = (w.reloads || 0) + 1; }, ChatFrame1: chat, IsShiftKeyDown: () => [!!w.shift], NUM_CHAT_WINDOWS: 1, issecretvalue: (v) => [v instanceof Secret],
    UnitXP: () => [hide(w.xp.xp)], UnitXPMax: () => [hide(w.xp.max)], UnitLevel: () => [w.xp.level], GetXPExhaustion: () => [w.xp.rested || undefined], GetMaxLevelForPlayerExpansion: () => [w.xp.cap], IsXPUserDisabled: () => [w.xp.off],
    GetServerTime: () => [Math.floor(w.server + w.now)], RequestTimePlayed() { w.asked++; w.timers.push([w.now + 0.3, () => { w.fire('TIME_PLAYED_MSG', ...w.played); return []; }]); },
    UnitClass: () => ['Mage', 'MAGE'], RAID_CLASS_COLORS: T({ MAGE: T({ r: 0.25, g: 0.78, b: 0.92 }) }), CreateColor: (r, g, b, a = 1) => [T({ r: isnum(r, 'CreateColor'), g: isnum(g, 'CreateColor'), b: isnum(b, 'CreateColor'), a })],
    BreakUpLargeNumbers: (n) => [String(n).replace(/\B(?=(\d{3})+$)/g, G.get('GetLocale')()[0] === 'deDE' ? '.' : ',')],
    C_QuestLog: T({ GetNumQuestLogEntries: () => [w.quests.length], GetInfo: (i) => [w.quests[i - 1] && T(w.quests[i - 1])], IsComplete: (id) => [!!w.quests.find((q) => q.questID === id).done], ReadyForTurnIn: () => [false], RequestLoadQuestByID() {} }),
    GetQuestLogRewardXP: (id) => [(w.quests.find((q) => q.questID === id) || {}).xp || 0],
    StatusTrackingBarManager: region('Frame', UIParent),
  });
  const picker = region('Frame', UIParent); picker.shown = false; picker.level = 0; G.set('ColorPickerFrame', picker);
  Object.entries({ SetupColorPickerAndShow(f, o) { w.pick = o; w.picked = [o.get('r'), o.get('g'), o.get('b'), o.get('opacity')]; return []; }, GetColorRGB: () => w.picked.slice(0, 3), GetColorAlpha: () => [w.picked[3]] }).forEach(([k, f]) => picker.set(k, f));
  w.gain = (n) => { const x = w.xp; x.xp += n; if (x.xp >= x.max) { x.xp -= x.max; x.level++; x.max += 3000; w.fire('PLAYER_XP_UPDATE', 'player'); w.fire('PLAYER_LEVEL_UP', x.level); } else w.fire('PLAYER_XP_UPDATE', 'player'); };
  w.wait = (s) => { for (let i = 0; i < s * 20; i++) w.tick(1 / 20); };
  const ns = new Table(); w.ns = ns; w.T = T;
  const get = (o, ...ks) => ks.reduce((a, k) => a.get(k), o); w.get = (...ks) => get(ns, ...ks);
  w.lua = (code, name = 'test') => Lua.load(code, name, G)('XPAtelier', ns);
  if (opts.saved) w.lua('XPAtelierDB = ' + opts.saved);
  if (opts.char) w.lua('XPAtelierCharDB = ' + opts.char);
  const toc = fs.readFileSync(path.join(ADDON, 'XPAtelier.toc'), 'utf8');
  for (const f of toc.split('\n').map((s) => s.trim()).filter((s) => s && s[0] !== '#')) Lua.load(fs.readFileSync(path.join(ADDON, f.replace(/\\/g, '/')), 'latin1'), f, G, used)('XPAtelier', ns);
  w.fire = (e, ...a) => { for (const f of [...w.frames]) if (f.events.has(e)) { const u = f.unitEvents && f.unitEvents[e]; if (u && !u.includes(a[0])) continue; run(f, 'OnEvent', e, ...a); } };
  w.tick = (dt = 1 / 60) => { w.now += dt; for (const t of [...w.timers]) if (t[0] <= w.now) { w.timers.splice(w.timers.indexOf(t), 1); R.call(t[1], [], 'timer'); } for (const f of [...w.frames]) if ((f.scripts.OnUpdate || []).length && visible(f)) run(f, 'OnUpdate', dt); };
  w.click = (f, b = 'LeftButton') => { if (!visible(f)) throw new Error('click on a hidden frame'); w.canClick = true; try { run(f, 'OnClick', b, false); } finally { w.canClick = false; } };
  w.enter = (f) => run(f, 'OnEnter'); w.leave = (f) => run(f, 'OnLeave'); w.run = run; w.visible = visible;
  w.type = (e, t) => { w.focus = e; run(e, 'OnEditFocusGained'); e.text = t; run(e, 'OnTextChanged', true); };
  // opts.greet: show the window that opens after an installation or update
  w.start = () => { w.fire('ADDON_LOADED', 'XPAtelier'); if (!opts.greet) w.lua('XPAtelierDB.seen = C_AddOns.GetAddOnMetadata("XPAtelier", "Version")'); w.fire('PLAYER_LOGIN'); w.fire('PLAYER_ENTERING_WORLD', true, false); };
  w.each = (f, fn) => { fn(f); f.regions.forEach((r) => fn(r)); f.kids.forEach((k) => w.each(k, fn)); };
  w.byText = (root, text) => { let hit; w.each(root, (r) => { if (!hit && r.kind === 'FontString' && utf8(r.text) === text && visible(r)) hit = r; }); return hit && hit.parent; };

  /* Every visible region in drawing order, for dev/test/paint.js */
  w.scene = (root = UIParent) => (w.frames.forEach(w.place), withRects(() => {
    const order = [], ops = [];
    const strataOf = (f) => { for (; f; f = f.parent) if (f.strata) return STRATA.indexOf(f.strata); return 2; };
    const cross = (a, b) => (a ? { l: Math.max(a.l, b.l), r: Math.min(a.r, b.r), t: Math.min(a.t, b.t), b: Math.max(a.b, b.b) } : b);
    const walk = (f, alpha, clip) => { if (!f.shown) return; const r = rect(f); alpha *= f.alpha; if ((f.kind === 'ScrollFrame' || f.clips) && r) clip = cross(clip, r); const z = strataOf(f) * 1e5 + f.level * 40;
      for (const x of f.regions) if (x.shown && x.kind !== 'Mask') order.push([z + LAYERS.indexOf(x.layer) * 9 + (x.sub || 0) * 0.5, x, alpha * x.alpha, clip]);
      if ((f.kind === 'EditBox' && f.text) || f.kind === 'PlayerModel') order.push([z + 30, f, alpha, clip]); for (const k of f.kids) walk(k, alpha, clip); };
    walk(root, 1, null); order.sort((a, b) => a[0] - b[0]);
    const flat = (q) => [q.l, H - q.t, q.r - q.l, q.t - q.b];
    for (const [, x, a, clip] of order) {
      const q = rect(x); if (!q || a <= 0) continue; const o = { r: flat(q), a, clip: clip && flat(clip) };
      if (x.kind === 'Texture') { if (!x.solid && !x.tex) continue; Object.assign(o, { tex: x.solid ? null : x.tex, tc: x.tc, c: x.color, c2: x.color2, add: x.blend === 'ADD', rot: x.rot, slice: x.slice, wrap: x.wrap === 'REPEAT', masks: (x.masks || []).map((m) => { const mr = rect(m); if (!mr) throw new Error('mask without anchor'); return { r: flat(mr), tex: m.tex }; }) }); }
      else if (x.kind === 'PlayerModel') o.model = String(x.model);
      else { const edit = x.kind === 'EditBox'; Object.assign(o, { text: utf8(x.text), size: x.font[1], c: x.color, just: edit ? 'LEFT' : x.just, inset: edit ? x.inset || 0 : 0, wraps: !edit && x.wrap, mid: edit, outline: x.flags }); }
      ops.push(o);
    }
    return ops;
  }));
  /* Text that does not fit: [text, needed, available] */
  w.overflow = (root) => withRects(() => { const bad = []; w.each(root, (r) => { if (r.kind !== 'FontString' || !r.text || !visible(r)) return; const q = rect(r); if (!q) return bad.push([utf8(r.text), 'no anchor']); measure(r, r.wrap ? r.w || q.r - q.l : 0); if (!r.wrap && r.need > q.r - q.l + 1) bad.push([utf8(r.text), Math.round(r.need), Math.round(q.r - q.l)]); if (r.cut) bad.push([utf8(r.text), 'lines', r.lines, r.maxLines]); }); return bad; });
  w.UIParent = UIParent; w.tooltip = GameTooltip;
  return w;
}

module.exports = { client, Secret, Lua, utf8, bytes, ADDON, W, H };
