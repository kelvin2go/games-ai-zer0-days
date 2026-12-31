// PROTOTYPE - NOT FOR PRODUCTION
const assert = require('node:assert/strict');
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const server = require('./serve.cjs');

async function run() {
  let browser;
  const errors = [];
  try {
    await new Promise((resolve, reject) => {
      server.once('error', reject);
      server.listen(0, '127.0.0.1', resolve);
    });
    const url = `http://127.0.0.1:${server.address().port}/`;
    browser = await chromium.launch();
    async function open() {
      const page = await browser.newPage();
      page.setDefaultTimeout(5000);
      page.on('pageerror', error => errors.push(error.message));
      await page.goto(url);
      return page;
    }

    let page = await open();
    await page.click('#start');
    assert.match(await page.textContent('#timer'), /\d+ s left/);
    assert.ok(await page.locator('[data-choice=crimson]').isDisabled());
    await page.waitForFunction(() => document.querySelector('#audio').duration === 4);
    await page.locator('#audio').evaluate(audio => audio.play());
    await page.waitForFunction(() => document.querySelector('#audio').currentTime > 0.05);
    await page.click('#pause');
    assert.ok(await page.locator('#audio').evaluate(audio => audio.paused));
    assert.ok(await page.locator('#controls').isHidden());
    await page.click('#pause');
    await page.locator('[data-time="2.4"]').press('Enter');
    await page.waitForFunction(() => {
      const audio = document.querySelector('#audio');
      return !audio.seeking && Math.abs(audio.currentTime - 2.4) < 0.03;
    });
    await page.locator('#mark').press('Enter');
    assert.match(await page.textContent('#clue'), /0\.4 seconds late/);
    await page.locator('[data-choice=cyan]').press('Enter');
    assert.match(await page.textContent('#effects'), /Cyber-Forensics unlocked/);
    assert.equal(await page.evaluate(() => document.activeElement.id), 'result-title');
    const headline = await page.textContent('#headline');
    await page.reload();
    assert.equal(await page.textContent('#headline'), headline);
    await page.click('#replay');
    assert.equal(await page.evaluate(() => document.activeElement.id), 'start');
    await page.reload();
    assert.ok(await page.locator('#setup').isVisible());
    await page.close();
    console.log('PASS: timed Cyan, WAV playback and seeking, pause/resume, keyboard controls, focus, reload, and replay');

    page = await open();
    await page.locator('#audio').evaluate(audio => { audio.muted = true; });
    await page.check('#untimed');
    await page.click('#start');
    assert.equal(await page.textContent('#timer'), 'Untimed');
    assert.ok(await page.locator('#pause').isHidden());
    await page.click('[data-time="2"]');
    await page.click('#mark');
    assert.match(await page.textContent('#clue'), /No anomaly/);
    await page.click('[data-time="2.4"]');
    await page.click('#mark');
    assert.match(await page.textContent('#clue'), /0\.4 seconds late/);
    await page.click('[data-choice=amber]');
    assert.match(await page.textContent('#effects'), /Follow-up queued/);
    assert.notEqual(await page.textContent('#headline'), headline);
    await page.close();
    console.log('PASS: muted untimed Amber, incorrect/correct marking, and distinct headline');

    page = await open();
    await page.check('#equipped');
    await page.click('#start');
    assert.ok(await page.locator('[data-choice=crimson]').isEnabled());
    await page.click('[data-choice=crimson]');
    assert.match(await page.textContent('#effects'), /Suspicion \+1/);
    await page.close();

    page = await open();
    await page.clock.install();
    await page.click('#start');
    await page.clock.fastForward(11000);
    assert.equal(await page.textContent('#result-title'), 'Call window expired');
    assert.deepEqual(errors, []);
    console.log('PASS: equipped Crimson, simulated timeout, and no uncaught page errors');
  } finally {
    try {
      if (browser) await browser.close();
    } finally {
      server.close();
    }
  }
}

run().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
