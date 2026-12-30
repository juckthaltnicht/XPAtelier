/* Helpers for .github/workflows/release.yml
 * node dev/release.js info     prints the version and writes the release notes
 * node dev/release.js check    tests the CurseForge token and finds the game versions, uploads nothing
 * node dev/release.js upload   sends the built ZIP to CurseForge (needs CF_API_TOKEN and CF_PROJECT_ID) */
'use strict';
const fs = require('fs'), path = require('path');
const root = path.join(__dirname, '..'), read = (f) => fs.readFileSync(path.join(root, 'XPAtelier', f), 'utf8').replace(/\r\n/g, '\n');
const SITE = 'https://wow.curseforge.com';
// CurseForge's id for each game. Only versions of games listed here are marked as supported.
const GAMES = { forever: 88568 };

const toc = read('XPAtelier.toc'), version = toc.match(/^## Version: (\S+)/m)[1];
const interfaces = toc.match(/^## Interface: (.+)$/m)[1].split(',').map(Number);

/* The top entry of the changelog, without the version line. */
function notes(text, v) {
  const lines = text.split('\n');
  if (lines[0] !== v) throw new Error('the changelog does not start with ' + v);
  const end = lines.findIndex((l, i) => i && /^\d+\.\d+\.\d+$/.test(l));
  return lines.slice(1, end < 0 ? undefined : end).join('\n').trim();
}

/* 16001 -> 1.60.1 */
const gameVersion = (n) => [Math.floor(n / 10000), Math.floor(n / 100) % 100, n % 100].join('.');

/* Ids of the CurseForge game versions that match the TOC. */
function pick(versions, numbers) {
  const names = new Set(numbers.filter((n) => n >= 16000 && n < 17000).map(gameVersion));
  return versions.filter((v) => v.gameVersionTypeID === GAMES.forever && names.has(v.name)).map((v) => v.id);
}

async function call(url, token, options = {}) {
  const r = await fetch(SITE + url, { ...options, headers: { 'X-Api-Token': token }, signal: AbortSignal.timeout(120000) });
  const text = await r.text();
  if (!r.ok) throw new Error(`CurseForge answered ${r.status}: ${text.slice(0, 300)}`);
  return JSON.parse(text);
}

async function check() {
  const token = process.env.CF_API_TOKEN, project = process.env.CF_PROJECT_ID;
  if (!token || !/^\d+$/.test(project || '')) throw new Error('CF_API_TOKEN or CF_PROJECT_ID is missing');
  const gameVersions = pick(await call('/api/game/versions', token), interfaces);
  if (!gameVersions.length) throw new Error('CurseForge knows none of these game versions: ' + interfaces);
  return { token, project, gameVersions };
}

async function upload() {
  const { token, project, gameVersions } = await check();
  const file = `XPAtelier-${version}.zip`, form = new FormData();
  form.set('metadata', JSON.stringify({ displayName: 'XP Atelier ' + version, changelog: notes(read('CHANGELOG.txt'), version), changelogType: 'markdown', gameVersions, releaseType: 'release' }));
  form.set('file', new Blob([fs.readFileSync(path.join(root, 'dist', file))], { type: 'application/zip' }), file);
  const { id } = await call(`/api/projects/${project}/upload-file`, token, { method: 'POST', body: form });
  console.log(`Uploaded ${file} to CurseForge, file ${id}`);
}

if (require.main === module) {
  const fail = (e) => { console.error(e.message); process.exit(1); };
  if (process.argv[2] === 'upload') upload().catch(fail);
  else if (process.argv[2] === 'check') check().then((r) => console.log('The token works. Game versions: ' + r.gameVersions)).catch(fail);
  else {
    fs.mkdirSync(path.join(root, 'dist'), { recursive: true });
    fs.writeFileSync(path.join(root, 'dist', 'notes.md'), notes(read('CHANGELOG.txt'), version) + '\n');
    console.log('version=' + version);
  }
}
module.exports = { notes, gameVersion, pick, check, upload };
