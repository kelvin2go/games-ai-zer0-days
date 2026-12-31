// PROTOTYPE - NOT FOR PRODUCTION
'use strict';
const cfg = window.DESK;
const $ = id => document.getElementById(id);
const saveKey = 'nova-ghost-call-v1';
const choices = [...document.querySelectorAll('[data-choice]')];
let run = null, deadline = 0, interval = 0;
const audio = $('audio');
let pendingSeek = null;
function setPosition(t, moveAudio = false) {
  t = Math.min(cfg.duration, Math.max(0, t));
  $('seek').value = t;
  const x = 400 * t / cfg.duration;
  $('cursor').setAttribute('x1', x);
  $('cursor').setAttribute('x2', x);
  $('position').textContent = `${t.toFixed(2)} s`;
  $('seek').setAttribute('aria-valuetext', `${t.toFixed(2)} seconds`);
  if (moveAudio) {
    pendingSeek = audio.readyState ? null : t;
    if (audio.readyState) audio.currentTime = t;
  }
}
function render() {
  const playing = run && !run.outcome;
  $('setup').hidden = Boolean(run);
  $('case').hidden = !playing;
  $('results').hidden = !run?.outcome;
  if (playing) {
    $('controls').hidden = run.paused;
    $('paused').hidden = !run.paused;
    $('pause').hidden = run.untimed;
    $('pause').textContent = run.paused ? 'Resume' : 'Pause';
    $('pause').setAttribute('aria-pressed', String(run.paused));
    choices.find(b => b.dataset.choice === 'crimson').disabled = !run.equipped;
    $('gate').textContent = run.equipped ? 'Phantom-Voice equipped. Claiming the signal raises Suspicion.' : 'Crimson unavailable: Phantom-Voice is not equipped.';
    $('clue').textContent = run.marked ? 'Anomaly marked: the laugh lands 0.4 seconds late.' : 'No anomaly marked.';
  }
  const result = run?.outcome && cfg.outcomes[run.outcome];
  if (result) {
    $('result-title').textContent = result.title;
    $('effects').textContent = result.effects;
    $('finding').textContent = run.marked ? 'Evidence: the laugh landed 0.4 seconds late.' : 'No anomaly was marked.';
  }
  $('headline').textContent = result ? result.headline : 'Standing by for a confirmed outcome.';
}
function finish(choice) {
  if (!run || run.outcome || run.paused || (choice === 'crimson' && !run.equipped)) return;
  if (!run.untimed && performance.now() >= deadline) choice = 'timeout';
  run.outcome = choice;
  clearInterval(interval);
  audio.pause();
  try { localStorage.setItem(saveKey, JSON.stringify({ outcome: choice, marked: run.marked })); } catch {}
  render();
  $('result-title').focus();
}
function tick(now = performance.now()) {
  if (!run || run.outcome) return;
  if (run.untimed) { $('timer').textContent = 'Untimed'; return; }
  const ms = run.paused ? run.remaining : deadline - now;
  $('timer').textContent = `${Math.max(0, Math.ceil(ms / 1000))} s left`;
  if (ms <= 0) finish('timeout');
}
$('start').onclick = () => {
  run = { untimed: $('untimed').checked, equipped: $('equipped').checked, remaining: cfg.seconds * 1000, paused: false, marked: false };
  deadline = performance.now() + run.remaining;
  setPosition(0, true);
  render(); tick();
  $('case-title').focus();
  if (!run.untimed) interval = setInterval(tick, 75);
};
$('pause').onclick = () => {
  const now = performance.now();
  tick(now);
  if (!run || run.outcome || run.untimed) return;
  if (run.paused) deadline = now + run.remaining;
  else { run.remaining = deadline - now; audio.pause(); }
  run.paused = !run.paused;
  render(); tick();
};
$('seek').oninput = e => setPosition(Number(e.target.value), true);
audio.onloadedmetadata = () => {
  if (pendingSeek === null) return;
  audio.currentTime = pendingSeek;
  pendingSeek = null;
};
audio.ontimeupdate = () => {
  if (pendingSeek === null && run && !run.outcome && !run.paused && !$('seek').matches(':active')) {
    setPosition(audio.currentTime);
  }
};
document.querySelectorAll('[data-time]').forEach(b => b.onclick = () => setPosition(Number(b.dataset.time), true));
$('mark').onclick = () => {
  tick();
  if (!run || run.outcome || run.paused) return;
  if (Math.abs(Number($('seek').value) - cfg.laugh) <= .101) run.marked = true;
  $('clue').textContent = run.marked ? `Anomaly marked: the laugh lands ${(cfg.laugh - cfg.cue).toFixed(1)} seconds late.` : 'No anomaly at that position. Compare the expected reaction with the laugh.';
};
choices.forEach(b => b.onclick = () => finish(b.dataset.choice));
$('replay').onclick = () => {
  try { localStorage.removeItem(saveKey); } catch {}
  run = null;
  render();
  $('start').focus();
};
try {
  const saved = JSON.parse(localStorage.getItem(saveKey));
  if (saved && Object.hasOwn(cfg.outcomes, saved.outcome)) run = saved;
} catch {}
setPosition(0); render();
