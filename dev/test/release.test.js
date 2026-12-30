/* node dev/test/release.test.js */
'use strict';
const test = require('node:test'), assert = require('node:assert'), fs = require('fs'), path = require('path'), os = require('os');
const { notes, gameVersion, pick, check, upload } = require('../release.js');

test('changelog: only the newest entry', () => {
  assert.equal(notes('1.2.0\n- New.\n- Better.\n\n1.1.0\n- Old.\n', '1.2.0'), '- New.\n- Better.');
  assert.equal(notes('1.0.0\n- First.\n', '1.0.0'), '- First.');
  assert.throws(() => notes('1.1.0\n- Old.\n', '1.2.0'));
});

test('game versions: matched by name and game', () => {
  assert.deepEqual([16001, 11509, 120107].map(gameVersion), ['1.60.1', '1.15.9', '12.1.7']);
  const list = [{ id: 1, gameVersionTypeID: 88568, name: '1.60.1' }, { id: 2, gameVersionTypeID: 517, name: '12.1.7' }, { id: 3, gameVersionTypeID: 517, name: '1.60.1' }];
  assert.deepEqual(pick(list, [16001, 16002, 120107]), [1]);
});

test('upload: request as CurseForge documents it, errors are reported', async (t) => {
  const version = fs.readFileSync(path.join(__dirname, '../../XPAtelier/XPAtelier.toc'), 'utf8').match(/^## Version: (\S+)/m)[1], zip = path.join(__dirname, '../../dist', `XPAtelier-${version}.zip`);
  if (!fs.existsSync(zip)) return t.skip('build first');
  const calls = [], old = globalThis.fetch, log = console.log; let status = 200;
  process.env.CF_API_TOKEN = 'test'; process.env.CF_PROJECT_ID = '123'; console.log = () => {};
  globalThis.fetch = async (url, o) => { calls.push([url, o]); return new Response(JSON.stringify(/versions$/.test(url) ? [{ id: 7, gameVersionTypeID: 88568, name: '1.60.1' }] : { id: 9 }), { status: /upload/.test(url) ? status : 200 }); };
  try {
    assert.deepEqual((await check()).gameVersions, [7]); assert.equal(calls.length, 1, 'a check uploads nothing'); calls.length = 0;
    await upload();
    const [url, o] = calls[1], m = JSON.parse(o.body.get('metadata'));
    assert.equal(url, 'https://wow.curseforge.com/api/projects/123/upload-file'); assert.equal(o.method, 'POST'); assert.equal(o.headers['X-Api-Token'], 'test');
    assert.deepEqual(m.gameVersions, [7]); assert.equal(m.releaseType, 'release'); assert.ok(m.changelog.startsWith('- ')); assert.equal(o.body.get('file').size, fs.statSync(zip).size); assert.equal(o.body.get('file').name, `XPAtelier-${version}.zip`);
    status = 403; await assert.rejects(upload(), /403/);
    delete process.env.CF_API_TOKEN; await assert.rejects(upload(), /missing/);
  } finally { globalThis.fetch = old; console.log = log; delete process.env.CF_PROJECT_ID; }
});
