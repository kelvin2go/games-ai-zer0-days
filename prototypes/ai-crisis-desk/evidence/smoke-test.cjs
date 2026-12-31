// PROTOTYPE - NOT FOR PRODUCTION
'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const read = name => fs.readFileSync(path.join(__dirname, '..', name), 'utf8');
const html = read('index.html');
const storage = new Map();

function boot() {
  let now = 0, timer, focused;
  const element = (dataset = {}) => ({
    dataset, value: '', checked: false, readyState: 1, currentTime: 0,
    setAttribute() {}, focus() { focused = this; }, pause() {}, matches() { return false; }
  });
  const ids = Object.fromEntries([...html.matchAll(/\bid="([^"]+)"/g)].map(([, id]) => [id, element()]));
  const data = key => [...html.matchAll(new RegExp(`data-${key}="([^"]+)"`, 'g'))]
    .map(([, value]) => element({ [key]: value }));
  const lists = { '[data-choice]': data('choice'), '[data-time]': data('time') };
  const context = vm.createContext({
    window: {}, document: { getElementById: id => ids[id], querySelectorAll: selector => lists[selector] },
    localStorage: {
      getItem: key => storage.get(key) ?? null,
      setItem: (key, value) => storage.set(key, value), removeItem: key => storage.delete(key)
    },
    performance: { now: () => now },
    setInterval: callback => { timer = callback; return 1; },
    clearInterval: () => { timer = undefined; }
  });
  for (const file of ['config.js', 'game.js']) vm.runInContext(read(file), context, { filename: file });
  return {
    ids, choose: Object.fromEntries(lists['[data-choice]'].map(b => [b.dataset.choice, b])),
    cues: Object.fromEntries(lists['[data-time]'].map(b => [b.dataset.time, b])),
    advance(ms, runTick = true) { now += ms; if (runTick) timer?.(); },
    focus: () => focused
  };
}

let d = boot();
d.ids.start.onclick();
assert.equal(d.ids.timer.textContent, '10 s left');
assert.equal(d.choose.crimson.disabled, true);
d.choose.crimson.onclick();
assert.equal(d.ids.results.hidden, true);
d.cues['2'].onclick(); d.ids.mark.onclick();
assert.match(d.ids.clue.textContent, /No anomaly/);
d.cues['2.4'].onclick(); d.ids.mark.onclick();
assert.match(d.ids.clue.textContent, /0\.4 seconds late/);
d.choose.cyan.onclick();
assert.match(d.ids.effects.textContent, /Cyber-Forensics unlocked/);
assert.equal(d.focus(), d.ids['result-title']);
const headline = d.ids.headline.textContent;
d = boot();
assert.equal(d.ids.headline.textContent, headline);
assert.match(d.ids.finding.textContent, /0\.4 seconds late/);
d.ids.replay.onclick();
assert.equal(storage.size, 0);
assert.equal(d.focus(), d.ids.start);

d = boot(); d.ids.untimed.checked = true; d.ids.equipped.checked = true;
d.ids.start.onclick(); d.advance(60000);
assert.equal(d.ids.timer.textContent, 'Untimed');
assert.equal(d.choose.crimson.disabled, false);
d.choose.crimson.onclick();
assert.match(d.ids.effects.textContent, /Suspicion \+1/);
d.ids.replay.onclick();

d = boot(); d.ids.start.onclick(); d.advance(3000); d.ids.pause.onclick(); d.advance(60000);
assert.equal(d.ids.timer.textContent, '7 s left');
assert.equal(d.ids.controls.hidden, true);
d.ids.pause.onclick(); d.advance(6999);
assert.equal(d.ids.results.hidden, true);
d.advance(1);
assert.match(d.ids['result-title'].textContent, /expired/);
d.ids.replay.onclick();

d = boot(); d.ids.start.onclick(); d.choose.amber.onclick();
assert.match(d.ids.effects.textContent, /Follow-up queued/);
assert.match(d.ids.finding.textContent, /No anomaly/);
d.ids.replay.onclick();

d = boot(); d.ids.start.onclick(); d.advance(10000, false); d.choose.cyan.onclick();
assert.match(d.ids['result-title'].textContent, /expired/);
d.ids.replay.onclick();

d = boot(); d.ids.start.onclick();
assert.equal(storage.size, 0);
assert.equal(boot().ids.setup.hidden, false);
console.log('PASS: clue marking, all four outcomes, equipment gating, untimed mode, pause/resume, deadline race, reload, and replay.');
