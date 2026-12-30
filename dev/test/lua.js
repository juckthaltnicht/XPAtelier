/* A small Lua 5.1 implementation (Lua -> JavaScript) used only to test the add-on outside the game.
 * Strings are byte strings (one char per byte), functions take arguments and return arrays. */
'use strict';

/* ---------- Lexer ---------- */
const KW = new Set('and break do else elseif end false for function if in local nil not or repeat return then true until while'.split(' '));
function lex(src, file) {
  const out = []; let i = 0, line = 1;
  const err = (m) => { throw new SyntaxError(`${file}:${line}: ${m}`); };
  const long = () => { // at '[': returns content or null
    const m = /^\[(=*)\[/.exec(src.slice(i, i + 20)); if (!m) return null;
    const close = ']' + m[1] + ']', e = src.indexOf(close, i + m[0].length); if (e < 0) err('unfinished long string');
    let s = src.slice(i + m[0].length, e); line += (src.slice(i, e).match(/\n/g) || []).length; i = e + close.length;
    return s.replace(/^\r?\n/, '');
  };
  while (i < src.length) {
    const c = src[i];
    if (c === '\n') { line++; i++; continue; }
    if (/\s/.test(c)) { i++; continue; }
    if (src.startsWith('--', i)) { i += 2; if (src[i] === '[' && long() !== null) continue; while (i < src.length && src[i] !== '\n') i++; continue; }
    const L = line; let m;
    if (/[A-Za-z_]/.test(c)) { m = /^[A-Za-z0-9_]+/.exec(src.slice(i, i + 200))[0]; i += m.length; out.push({ t: KW.has(m) ? m : 'name', v: m, L }); continue; }
    if (/[0-9]/.test(c) || (c === '.' && /[0-9]/.test(src[i + 1]))) { m = /^(0[xX][0-9a-fA-F]+|[0-9]*\.?[0-9]*([eE][+-]?[0-9]+)?)/.exec(src.slice(i, i + 60))[0]; i += m.length; if (/[A-Za-z_]/.test(src[i] || '')) err('malformed number'); out.push({ t: 'num', v: Number(m), L }); continue; }
    if (c === '"' || c === "'") {
      let s = ''; i++;
      while (src[i] !== c) {
        if (i >= src.length || src[i] === '\n') err('unfinished string');
        if (src[i] === '\\') {
          i++; const e = src[i]; const d = /^[0-9]{1,3}/.exec(src.slice(i, i + 3));
          if (d) { s += String.fromCharCode(+d[0]); i += d[0].length; continue; }
          if (e === '\n') line++;
          const map = { n: '\n', t: '\t', r: '\r', a: '\x07', b: '\b', f: '\f', v: '\v', '\\': '\\', '"': '"', "'": "'", '\n': '\n' };
          if (!(e in map)) err('invalid escape \\' + e); s += map[e]; i++; continue;
        }
        s += src[i++];
      }
      i++; out.push({ t: 'str', v: s, L }); continue;
    }
    if (c === '[') { const s = long(); if (s !== null) { out.push({ t: 'str', v: s, L }); continue; } }
    m = /^(\.\.\.|\.\.|==|~=|<=|>=|[-+*\/%^#<>=(){}\[\];:,.])/.exec(src.slice(i, i + 3)); if (!m) err('unexpected symbol ' + c);
    i += m[0].length; out.push({ t: m[0], v: m[0], L });
  }
  out.push({ t: 'eof', v: '<eof>', L: line }); return out;
}

/* ---------- Compiler ---------- */
const BIN = { or: [1, 1], and: [2, 2], '<': [3, 3], '>': [3, 3], '<=': [3, 3], '>=': [3, 3], '~=': [3, 3], '==': [3, 3], '..': [5, 4], '+': [6, 6], '-': [6, 6], '*': [7, 7], '/': [7, 7], '%': [7, 7], '^': [10, 9] };
function compile(src, file, globalsUsed) {
  const T = lex(src, file); let p = 0, uid = 0, scopes = [], fnDepth = [];
  const pos = () => JSON.stringify(`${file}:${T[p].L}`);
  const err = (m) => { throw new SyntaxError(`${file}:${T[p].L}: ${m} near '${T[p].v}'`); };
  const is = (t) => T[p].t === t; const opt = (t) => (is(t) ? (p++, true) : false);
  const want = (t) => (is(t) ? T[p++] : err(`'${t}' expected`));
  const push = () => scopes.push(new Map()), pop = () => scopes.pop();
  const decl = (n) => { const j = `${n}$${++uid}`; scopes[scopes.length - 1].set(n, j); return j; };
  const find = (n) => { for (let i = scopes.length - 1; i >= 0; i--) if (scopes[i].has(n)) return scopes[i].get(n); return null; };
  const S = JSON.stringify;
  // expressions: { js, multi (js yields an array), kind }
  const one = (e) => (e.multi ? `R.one(${e.js})` : e.js);
  const list = (es) => '[' + es.map((e, i) => (e.multi && i === es.length - 1 ? `...${e.js}` : one(e))).join(',') + ']';
  function exprlist() { const es = [expr()]; while (opt(',')) es.push(expr()); return es; }
  function args() {
    if (is('str')) return [{ js: S(T[p++].v) }]; if (is('{')) return [table()];
    want('('); if (opt(')')) return []; const es = exprlist(); want(')'); return es;
  }
  function primary() {
    let e; const P = pos();
    if (is('name')) { const n = T[p++].v, l = find(n); if (!l && globalsUsed) globalsUsed.add(n); e = l ? { js: l, kind: 'local' } : { js: `R.gget(G,${S(n)})`, kind: 'global', n }; }
    else if (opt('(')) { e = { js: `(${one(expr())})` }; want(')'); } else err('unexpected symbol');
    for (;;) {
      const Q = pos();
      if (opt('.')) { const k = S(want('name').v); e = { js: `R.index(${one(e)},${k},${Q})`, kind: 'index', o: one(e), k, Q }; }
      else if (opt('[')) { const k = one(expr()); want(']'); e = { js: `R.index(${one(e)},${k},${Q})`, kind: 'index', o: one(e), k, Q }; }
      else if (opt(':')) { const k = S(want('name').v), a = args(); e = { js: `R.method(${one(e)},${k},${list(a)},${Q})`, multi: true, call: true }; }
      else if (is('(') || is('str') || is('{')) { if (is('(') && T[p].L !== T[p - 1].L) err('ambiguous syntax (function call x new statement)'); const a = args(); e = { js: `R.call(${one(e)},${list(a)},${Q})`, multi: true, call: true }; }
      else return e;
    }
  }
  function table() {
    want('{'); const items = []; let n = 0, tail = 'null';
    while (!is('}')) {
      if (is('name') && T[p + 1].t === '=') { const k = S(T[p].v); p += 2; items.push(`[${k},${one(expr())}]`); }
      else if (opt('[')) { const k = one(expr()); want(']'); want('='); items.push(`[${k},${one(expr())}]`); }
      else { const e = expr(); if (e.multi && (is('}') || (T[p + 1].t === '}' && /[,;]/.test(T[p].t)))) tail = `[${n},${e.js}]`; else items.push(`[${++n},${one(e)}]`); }
      if (!opt(',') && !opt(';')) break;
    }
    want('}'); return { js: `R.table([${items.join(',')}],${tail})` };
  }
  function func(self) {
    push(); const ps = []; let va = false; if (self) ps.push(decl('self'));
    want('('); if (!is(')')) do { if (opt('...')) { va = true; break; } ps.push(decl(want('name').v)); } while (opt(',')); want(')');
    fnDepth.push(va); if (va) ps.push('...va$'); const b = block(); fnDepth.pop(); want('end'); pop();
    return { js: `(function(${ps.join(',')}){${b}return [];})` };
  }
  function simple() {
    const P = pos();
    if (is('num')) return { js: `${T[p++].v}` }; if (is('str')) return { js: S(T[p++].v) };
    if (opt('nil')) return { js: 'undefined' }; if (opt('true')) return { js: 'true' }; if (opt('false')) return { js: 'false' };
    if (opt('...')) { if (!fnDepth[fnDepth.length - 1]) err("cannot use '...' outside a vararg function"); return { js: 'va$', multi: true }; }
    if (is('{')) return table(); if (opt('function')) return func();
    return primary();
  }
  function expr(limit = 0) {
    let l; const P = pos();
    if (opt('not')) l = { js: `!R.truthy(${one(expr(8))},${P})` }; else if (opt('-')) l = { js: `R.arith('neg',${one(expr(8))},0,${P})` }; else if (opt('#')) l = { js: `R.len(${one(expr(8))},${P})` }; else l = simple();
    while (BIN[T[p].t] && BIN[T[p].t][0] > limit) {
      const Q = pos(), op = T[p++].t, r = expr(BIN[op][1]), a = one(l), b = one(r);
      if (op === 'and') l = { js: `R.and(${a},()=>${b},${Q})` }; else if (op === 'or') l = { js: `R.or(${a},()=>${b},${Q})` };
      else if (op === '==') l = { js: `R.eq(${a},${b},${Q})` }; else if (op === '~=') l = { js: `!R.eq(${a},${b},${Q})` };
      else if ('<><=>='.includes(op)) l = { js: `R.cmp('${op}',${a},${b},${Q})` }; else if (op === '..') l = { js: `R.concat(${a},${b},${Q})` };
      else l = { js: `R.arith('${op}',${a},${b},${Q})` };
    }
    return l;
  }
  const store = (t, v) => { if (t.kind === 'local') return `${t.js}=${v};`; if (t.kind === 'global') { if (globalsUsed) globalsUsed.add('=' + t.n); return `R.gset(G,${S(t.n)},${v});`; } if (t.kind === 'index') return `R.setindex(${t.o},${t.k},${v},${t.Q});`; err('cannot assign'); };
  function block(noScope) {
    if (!noScope) push(); let o = '';
    for (;;) {
      if (opt(';')) continue;
      if (is('return')) { p++; const es = is('end') || is('eof') || is('else') || is('elseif') || is('until') || is(';') ? [] : exprlist(); opt(';'); o += `return ${list(es)};`; break; }
      if (opt('break')) { opt(';'); o += 'break;'; break; }
      if (['end', 'eof', 'else', 'elseif', 'until'].includes(T[p].t)) break;
      o += statement() + '\n';
    }
    if (!noScope) pop(); return o;
  }
  function statement() {
    const P = pos();
    if (opt('if')) { let o = `if(R.truthy(${one(expr())},${P})){`; want('then'); o += block() + '}'; for (;;) { const Q = pos(); if (opt('elseif')) { o += `else if(R.truthy(${one(expr())},${Q})){`; want('then'); o += block() + '}'; } else if (opt('else')) { o += `else{${block()}}`; want('end'); return o; } else { want('end'); return o; } } }
    if (opt('while')) { const c = one(expr()); want('do'); const b = block(); want('end'); return `while(R.truthy(${c},${P})){R.tick(${P});${b}}`; }
    if (opt('do')) { const b = block(); want('end'); return `{${b}}`; }
    if (opt('repeat')) { push(); const b = block(true); want('until'); const c = one(expr()); pop(); return `do{R.tick(${P});${b}if(R.truthy(${c},${P}))break;}while(true);`; }
    if (opt('for')) {
      const n = want('name').v;
      if (opt('=')) { const a = one(expr()); want(','); const b = one(expr()), c = opt(',') ? one(expr()) : '1'; want('do'); push(); const v = decl(n), h = 'h$' + ++uid, body = block(); pop(); want('end'); return `for(let ${h}=R.num(${a},${P}),e$=R.num(${b},${P}),s$=R.num(${c},${P});s$>0?${h}<=e$:${h}>=e$;${h}+=s$){let ${v}=${h};${body}}`; }
      const ns = [n]; while (opt(',')) ns.push(want('name').v); want('in'); const es = exprlist(); want('do'); push(); const vs = ns.map(decl), body = block(); pop(); want('end');
      return `{let [f$,s$,c$]=${list(es)};for(;;){R.tick(${P});let [${vs.join(',')}]=R.call(f$,[s$,c$],${P});if(${vs[0]}===undefined)break;c$=${vs[0]};${body}}}`;
    }
    if (opt('function')) {
      const n = want('name').v, l = find(n); let t = l ? { js: l, kind: 'local' } : { js: `R.gget(G,${S(n)})`, kind: 'global', n }, self = false;
      while (is('.') || is(':')) { self = T[p++].t === ':'; const k = S(want('name').v); t = { js: `R.index(${t.js},${k},${P})`, kind: 'index', o: t.js, k, Q: P }; if (self) break; }
      return store(t, func(self).js);
    }
    if (opt('local')) {
      if (opt('function')) { const v = decl(want('name').v); return `let ${v};${v}=${func().js};`; }
      const ns = [want('name').v]; while (opt(',')) ns.push(want('name').v);
      const es = opt('=') ? exprlist() : []; const js = es.length === 1 && ns.length === 1 ? null : list(es);
      const one1 = es.length === 1 && ns.length === 1 ? one(es[0]) : null; const vs = ns.map(decl);
      if (vs.length > 200) err('too many locals');
      return one1 !== null ? `let ${vs[0]}=${one1};` : es.length ? `let [${vs.join(',')}]=${js};` : `let ${vs.join(',')};`;
    }
    const e = primary();
    if (is('=') || is(',')) { const ts = [e]; while (opt(',')) ts.push(primary()); want('='); const es = exprlist(); if (ts.length === 1 && es.length === 1) return store(e, one(es[0])); const v = 'm$' + ++uid; return `{const ${v}=${list(es)};${ts.map((t, i) => store(t, `${v}[${i}]`)).join('')}}`; }
    if (!e.call) err('syntax error'); return e.js + ';';
  }
  fnDepth.push(true); push(); const b = block(); if (!is('eof')) err("'<eof>' expected");
  return `"use strict";return (function(...va$){${b}return [];})`;
}

/* ---------- Runtime ---------- */
class LuaError extends Error { constructor(v, pos) { super(typeof v === 'string' ? (pos ? pos + ': ' : '') + v : String(v)); this.value = typeof v === 'string' ? this.message : v; } }
class Secret { constructor(v) { this.v = v; } }
class Table {
  constructor() { this.m = new Map(); this.n = 0; this.mt = null; }
  get(k) { return this.m.get(k); }
  set(k, v) {
    if (v === undefined) { this.m.delete(k); if (typeof k === 'number' && k <= this.n && k >= 1 && k === Math.floor(k)) { if (k === this.n) { this.n--; while (this.n > 0 && !this.m.has(this.n)) this.n--; } } }
    else { this.m.set(k, v); if (k === this.n + 1) { this.n++; while (this.m.has(this.n + 1)) this.n++; } }
  }
}
const fail = (m, P) => { throw new LuaError(m, P); };
const type = (v) => (v === undefined ? 'nil' : v instanceof Secret ? type(v.v) : v instanceof Table ? 'table' : typeof v);
const noSecret = (v, what, P) => { if (v instanceof Secret) fail(`attempt to ${what} a secret value`, P); };
const fmtNum = (v) => { if (Number.isInteger(v) && Math.abs(v) < 1e15) return String(v); if (v !== v) return 'nan'; if (!isFinite(v)) return v > 0 ? 'inf' : '-inf'; return String(Number(v.toPrecision(14))); };
const tostr = (v) => (v === undefined ? 'nil' : typeof v === 'number' ? fmtNum(v) : typeof v === 'string' ? v : typeof v === 'boolean' ? String(v) : typeof v === 'function' ? 'function' : 'table');
const tonum = (v) => { if (typeof v === 'number') return v; if (typeof v === 'string' && /^\s*-?(0x[0-9a-f]+|\d+\.?\d*(e[+-]?\d+)?|\.\d+(e[+-]?\d+)?)\s*$/i.test(v)) return Number(v); return undefined; };
let strings, ticks = 0;
const R = {
  one: (a) => (a ? a[0] : undefined),
  tick(P) { if (++ticks > 5e7) fail('script ran too long', P); },
  gget(G, k) { return G.get(k); }, gset(G, k, v) { G.set(k, v); },
  truthy(v, P) { noSecret(v, 'perform boolean test on', P); return v !== undefined && v !== false; },
  and: (a, b, P) => (R.truthy(a, P) ? b() : a), or: (a, b, P) => (R.truthy(a, P) ? a : b()),
  eq(a, b, P) { noSecret(a, 'compare', P); noSecret(b, 'compare', P); return a === b; },
  cmp(op, a, b, P) { noSecret(a, 'compare', P); noSecret(b, 'compare', P); if (typeof a !== typeof b || (typeof a !== 'number' && typeof a !== 'string')) fail(`attempt to compare ${type(a)} with ${type(b)}`, P); return op === '<' ? a < b : op === '>' ? a > b : op === '<=' ? a <= b : a >= b; },
  num(v, P) { const n = tonum(v); if (n === undefined) fail(`number expected, got ${type(v)}`, P); return n; },
  arith(op, a, b, P) { noSecret(a, 'perform arithmetic on', P); noSecret(b, 'perform arithmetic on', P); const x = tonum(a), y = tonum(b); if (x === undefined || y === undefined) fail(`attempt to perform arithmetic on a ${type(x === undefined ? a : b)} value`, P);
    switch (op) { case '+': return x + y; case '-': return x - y; case '*': return x * y; case '/': return x / y; case '%': return x - Math.floor(x / y) * y; case '^': return x ** y; default: return -x; } },
  concat(a, b, P) { for (const v of [a, b]) if (typeof v !== 'string' && typeof v !== 'number') fail(`attempt to concatenate a ${type(v)} value`, P); return tostr(a) + tostr(b); },
  len(v, P) { noSecret(v, 'get length of', P); if (typeof v === 'string') return v.length; if (v instanceof Table) return v.n; fail(`attempt to get length of a ${type(v)} value`, P); },
  index(o, k, P) {
    noSecret(o, 'index', P); noSecret(k, 'index with', P);
    if (typeof o === 'string') return strings.get(k);
    if (!(o instanceof Table)) fail(`attempt to index a ${type(o)} value (field '${tostr(k)}')`, P);
    const v = o.m.get(k); if (v !== undefined || !o.mt) return v;
    const h = o.mt.get('__index'); if (h === undefined) return undefined; return typeof h === 'function' ? R.one(h(o, k)) : R.index(h, k, P);
  },
  setindex(o, k, v, P) { noSecret(o, 'index', P); noSecret(k, 'index with', P); if (!(o instanceof Table)) fail(`attempt to index a ${type(o)} value (field '${tostr(k)}')`, P); if (k === undefined || k !== k) fail('table index is nil', P); o.set(k, v); },
  call(f, a, P) { if (typeof f !== 'function') fail(`attempt to call a ${type(f)} value`, P); try { return f(...a) || []; } catch (e) { if (e instanceof LuaError) { (e.trace = e.trace || []).push(P); throw e; } if (e instanceof RangeError) fail('stack overflow', P); throw e; } },
  method(o, k, a, P) { const f = R.index(o, k, P); if (typeof f !== 'function') fail(`attempt to call method '${k}' (a ${type(f)} value)`, P); return R.call(f, [o, ...a], P); },
  table(items, tail) { const t = new Table(); for (const [k, v] of items) if (v !== undefined) t.set(k, v); if (tail) tail[1].forEach((v, i) => { if (v !== undefined) t.set(tail[0] + i + 1, v); }); return t; },
};

/* ---------- Lua patterns ---------- */
function classTest(c, cl) {
  const l = cl.toLowerCase(), code = c.charCodeAt(0); let r;
  switch (l) { case 'a': r = /[A-Za-z]/.test(c); break; case 'd': r = /[0-9]/.test(c); break; case 'l': r = /[a-z]/.test(c); break; case 's': r = /[ \t\n\r\f\v]/.test(c); break; case 'u': r = /[A-Z]/.test(c); break; case 'w': r = /[A-Za-z0-9]/.test(c); break; case 'x': r = /[0-9A-Fa-f]/.test(c); break; case 'p': r = code > 32 && code < 127 && !/[A-Za-z0-9]/.test(c); break; case 'c': r = code < 32 || code === 127; break; default: return cl === c; }
  return l === cl ? r : !r;
}
function match(s, si, pt, pi, caps, anchorCheck) {
  const single = (c, pi, ep) => { if (c === undefined) return false; const q = pt[pi]; if (q === '.') return true; if (q === '%') return classTest(c, pt[pi + 1]); if (q === '[') return set(c, pi, ep - 1); return q === c; };
  const set = (c, pi, ec) => { let neg = false, i = pi + 1; if (pt[i] === '^') { neg = true; i++; } for (; i < ec; i++) { if (pt[i] === '%') { i++; if (classTest(c, pt[i])) return !neg; } else if (pt[i + 1] === '-' && i + 2 < ec) { if (pt[i] <= c && c <= pt[i + 2]) return !neg; i += 2; } else if (pt[i] === c) return !neg; } return neg; };
  const end = (pi) => { const q = pt[pi++]; if (q === '%') { if (pi >= pt.length) fail('malformed pattern (ends with %)'); return pi + 1; } if (q === '[') { if (pt[pi] === '^') pi++; do { if (pi >= pt.length) fail('malformed pattern (missing ])'); if (pt[pi++] === '%') pi++; } while (pt[pi] !== ']'); return pi + 1; } return pi; };
  const go = (si, pi) => {
    if (pi >= pt.length) return si;
    if (pt[pi] === '(') { if (pt[pi + 1] === ')') { caps.push([si, -2]); const r = go(si, pi + 2); if (r < 0) caps.pop(); return r; } caps.push([si, -1]); const r = go(si, pi + 1); if (r < 0) caps.pop(); return r; }
    if (pt[pi] === ')') { let l = caps.length - 1; while (l >= 0 && caps[l][1] !== -1) l--; if (l < 0) fail('invalid pattern capture'); caps[l][1] = si - caps[l][0]; const r = go(si, pi + 1); if (r < 0) caps[l][1] = -1; return r; }
    if (pt[pi] === '$' && pi + 1 === pt.length) return si === s.length ? si : -1;
    const ep = end(pi), q = pt[ep], ok = (k) => k < s.length && single(s[k], pi, ep);
    if (q === '?') { if (ok(si)) { const r = go(si + 1, ep + 1); if (r >= 0) return r; } return go(si, ep + 1); }
    if (q === '*' || q === '+') { let n = 0; while (ok(si + n)) n++; for (const lo = q === '+' ? 1 : 0; n >= lo; n--) { const r = go(si + n, ep + 1); if (r >= 0) return r; } return -1; }
    if (q === '-') { for (;;) { const r = go(si, ep + 1); if (r >= 0) return r; if (ok(si)) si++; else return -1; } }
    return ok(si) ? go(si + 1, ep) : -1;
  };
  return go(si, pi);
}
const capv = (s, caps, a, b) => (caps.length ? caps.map(([p, l]) => (l === -2 ? p + 1 : s.substr(p, l))) : [s.slice(a, b)]);
function find(s, pt, init, plain, wantCaps) {
  let i = init === undefined ? 0 : init > 0 ? init - 1 : init < 0 ? Math.max(0, s.length + init) : 0; if (i > s.length) i = s.length;
  if (plain) { const k = s.indexOf(pt, i); return k < 0 ? null : { a: k, b: k + pt.length, caps: [] }; }
  const anchor = pt[0] === '^';
  do { const caps = [], e = match(s, i, pt, anchor ? 1 : 0, caps); if (e >= 0) return { a: i, b: e, caps }; i++; } while (i <= s.length && !anchor); return null;
}

/* ---------- Standard library ---------- */
function create() {
  const G = new Table(), fn = (t, o) => { for (const k in o) t.set(k, o[k]); return t; };
  const str = (v, n, f) => { if (v instanceof Secret) fail(`bad argument #${n} to '${f}' (secret value)`); if (typeof v === 'number') return tostr(v); if (typeof v !== 'string') fail(`bad argument #${n} to '${f}' (string expected, got ${type(v)})`); return v; };
  strings = fn(new Table(), {
    find(s, p, i, pl) { s = str(s, 1, 'find'); const r = find(s, str(p, 2, 'find'), i, pl); return r ? [r.a + 1, r.b, ...(r.caps.length ? capv(s, r.caps) : [])] : [undefined]; },
    match(s, p, i) { s = str(s, 1, 'match'); const r = find(s, str(p, 2, 'match'), i); return r ? capv(s, r.caps, r.a, r.b) : [undefined]; },
    gmatch(s, p) { s = str(s, 1, 'gmatch'); let i = 0; return [() => { while (i <= s.length) { const caps = [], e = match(s, i, p, 0, caps); if (e >= 0) { const a = i; i = e > i ? e : i + 1; return capv(s, caps, a, e); } i++; } return [undefined]; }]; },
    gsub(s, p, r, max = Infinity) {
      s = str(s, 1, 'gsub'); p = str(p, 2, 'gsub'); let i = 0, n = 0, o = ''; const anchor = p[0] === '^';
      while (n < max) { const caps = [], e = match(s, i, p, anchor ? 1 : 0, caps); if (e >= 0) { n++; const c = capv(s, caps, i, e); let v;
        if (typeof r === 'function') v = R.one(r(...c)); else if (r instanceof Table) v = r.get(c[0]); else v = str(r, 3, 'gsub').replace(/%(.)/gs, (_, d) => (d === '0' ? s.slice(i, e) : /[1-9]/.test(d) ? (c[d - 1] === undefined ? fail('invalid capture index') : tostr(c[d - 1])) : d));
        o += v === undefined || v === false ? s.slice(i, e) : tostr(v); }
        if (e > i) i = e; else if (i < s.length) o += s[i++]; else break; if (anchor) break; }
      return [o + s.slice(i), n];
    },
    format(f, ...a) { let i = 0; return [str(f, 1, 'format').replace(/%([-+ #0]*)(\d*)(?:\.(\d+))?([a-zA-Z%])/g, (_, fl, w, pr, c) => { if (c === '%') return '%'; const v = a[i++]; let s;
      if (v === undefined) fail(`bad argument #${i + 1} to 'format' (no value)`);
      if (c === 'd') s = String(Math.trunc(R.num(v))); else if (c === 'f') s = R.num(v).toFixed(pr === undefined ? 6 : +pr); else if (c === 's') { s = str(v, i + 1, 'format'); if (pr !== undefined) s = s.slice(0, +pr); } else if (c === 'x') s = R.num(v).toString(16); else if (c === 'X') s = R.num(v).toString(16).toUpperCase(); else fail(`invalid option '%${c}' to 'format'`);
      return fl.includes('-') ? s.padEnd(+w) : s.padStart(+w, fl.includes('0') ? '0' : ' '); })]; },
    sub(s, i, j = -1) { s = str(s, 1, 'sub'); const n = s.length; if (i < 0) i = Math.max(n + i + 1, 1); else if (i === 0) i = 1; if (j < 0) j = n + j + 1; return [s.slice(i - 1, Math.max(j, i - 1))]; },
    lower: (s) => [str(s, 1, 'lower').replace(/[A-Z]/g, (c) => c.toLowerCase())], upper: (s) => [str(s, 1, 'upper').replace(/[a-z]/g, (c) => c.toUpperCase())],
    len: (s) => [str(s, 1, 'len').length], rep: (s, n) => [s.repeat(Math.max(0, n))], byte: (s, i = 1) => [s.charCodeAt(i - 1)], char: (...c) => [String.fromCharCode(...c)],
  });
  const tbl = fn(new Table(), {
    insert(t, a, ...b) { if (b.length) { for (let i = t.n; i >= a; i--) t.m.set(i + 1, t.m.get(i)); const n = t.n; t.m.set(a, b[0]); t.n = n + 1; } else t.set(t.n + 1, a); return []; },
    remove(t, i) { const n = t.n; if (i === undefined) i = n; if (!n || i < 1 || i > n) return [undefined]; const v = t.m.get(i); for (let k = i; k < n; k++) t.m.set(k, t.m.get(k + 1)); t.m.delete(n); t.n = n - 1; return [v]; },
    concat(t, s = '') { const o = []; for (let i = 1; i <= t.n; i++) o.push(tostr(t.get(i))); return [o.join(s)]; },
    sort(t, f) { const a = []; for (let i = 1; i <= t.n; i++) a.push(t.get(i)); a.sort(f ? (x, y) => (R.truthy(R.one(f(x, y))) ? -1 : R.truthy(R.one(f(y, x))) ? 1 : 0) : (x, y) => (x < y ? -1 : x > y ? 1 : 0)); a.forEach((v, i) => t.m.set(i + 1, v)); return []; },
  });
  const m = {}; for (const k of ['abs', 'floor', 'ceil', 'sin', 'cos', 'sqrt', 'atan2', 'exp', 'log']) m[k] = (...a) => [Math[k](...a.map((x) => R.num(x)))];
  Object.assign(m, { max: (...a) => [Math.max(...a.map((x) => R.num(x)))], min: (...a) => [Math.min(...a.map((x) => R.num(x)))], rad: (d) => [(d * Math.PI) / 180], deg: (r) => [(r * 180) / Math.PI], random(a, b) { if (a === undefined) return [Math.random()]; if (b === undefined) { b = a; a = 1; } a = Math.trunc(R.num(a)); b = Math.trunc(R.num(b)); if (b < a) fail("bad argument to 'random' (interval is empty)"); return [a + Math.floor(Math.random() * (b - a + 1))]; } });
  const math = fn(new Table(), m); math.set('pi', Math.PI); math.set('huge', Infinity);
  const inext = (t, i) => { const v = R.index(t, i + 1); return v === undefined ? [undefined] : [i + 1, v]; };
  fn(G, {
    type: (v) => [type(v)], tostring: (v) => [tostr(v)], tonumber: (v, base) => [base ? (/^[0-9a-z]+$/i.test(v) && !Number.isNaN(parseInt(v, base)) ? parseInt(v, base) : undefined) : v instanceof Secret ? fail('secret value') : tonum(v)],
    ipairs: (t) => (t instanceof Table ? [inext, t, 0] : fail(`bad argument #1 to 'ipairs' (table expected, got ${type(t)})`)),
    pairs(t) { if (!(t instanceof Table)) fail(`bad argument #1 to 'pairs' (table expected, got ${type(t)})`); const ks = [...t.m.keys()]; let i = 0; return [() => { while (i < ks.length) { const k = ks[i++], v = t.m.get(k); if (v !== undefined) return [k, v]; } return [undefined]; }, t]; },
    next(t, k) { const ks = [...t.m.keys()], i = k === undefined ? 0 : ks.indexOf(k) + 1; return i < ks.length ? [ks[i], t.m.get(ks[i])] : [undefined]; },
    select(n, ...a) { return n === '#' ? [a.length] : a.slice(n - 1); },
    unpack(t, i = 1, j) { const o = []; for (let k = i; k <= (j === undefined ? t.n : j); k++) o.push(t.get(k)); return o; },
    pcall(f, ...a) { try { return [true, ...R.call(f, a, '')]; } catch (e) { if (e instanceof LuaError) return [false, e.value]; throw e; } },
    error: (v) => { throw new LuaError(v); }, assert: (v, m, ...r) => (R.truthy(v) ? [v, m, ...r] : fail(m || 'assertion failed!')),
    setmetatable(t, mt) { t.mt = mt || null; return [t]; }, getmetatable: (t) => [t.mt || undefined], rawget: (t, k) => [t.m.get(k)], rawset: (t, k, v) => { t.set(k, v); return [t]; },
    issecretvalue: (v) => [v instanceof Secret],
  });
  G.set('string', strings); G.set('table', tbl); G.set('math', math); G.set('_G', G);
  return G;
}
const load = (src, file, G, used) => new Function('R', 'G', compile(src, file, used))(R, G);
module.exports = { create, load, compile, R, Table, Secret, LuaError, tostr };
