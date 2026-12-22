const test = require('node:test');
const assert = require('node:assert');
const app = require('../src/app');
const pool = require('../src/config/db');

test('health and unknown routes', async (t) => {
  const server = app.listen(0);
  t.after(async () => { server.close(); await pool.end(); });
  const base = `http://localhost:${server.address().port}/api`;
  const health = await fetch(`${base}/health`);
  assert.strictEqual(health.status, 200);
  assert.strictEqual((await health.json()).data.database, 'connected');
  assert.strictEqual((await fetch(`${base}/nope`)).status, 404);
});
