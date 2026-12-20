const {chromium} = require('playwright-core');
const assert = require('node:assert/strict');

(async () => {
  const browser = await chromium.launch({channel: 'chrome', headless: true});
  try {
    const page = await browser.newPage({viewport: {width: 1200, height: 760}});
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    page.on('console', msg => { if (msg.type() === 'error') errors.push(msg.text()); });
    await page.goto(process.env.DEMO_URL || 'http://localhost:5177');
    await page.waitForFunction(() => document.querySelector('output').textContent.includes('fps'));
    const shape = page.locator('#shape');
    const motion = page.locator('#motion');
    const amount = page.locator('#amount');
    assert.equal(await shape.inputValue(), 'Saddle');
    await page.click('#orbit');
    for (const name of ['Cylinder', 'Sphere', 'Twist', 'Ripple', 'Saddle']) {
      await shape.selectOption(name);
      assert.equal(await motion.getAttribute('aria-pressed'), 'true');
      await page.waitForFunction(v => document.querySelector('#amount').value !== v, await amount.inputValue());
    }
    await motion.click();
    const held = await amount.inputValue();
    await shape.selectOption('Sphere');
    assert.equal(await motion.getAttribute('aria-pressed'), 'false');
    assert.equal(await amount.inputValue(), held);
    assert.deepEqual(errors, []);
    console.log('Animated saddle, live shape changes and held warp passed.');
  } finally {
    await browser.close();
  }
})();
