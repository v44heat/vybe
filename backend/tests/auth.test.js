const test = require('node:test');
const assert = require('node:assert');
const express = require('express');
const jwt = require('jsonwebtoken');
const app = require('../src/app');
const pool = require('../src/config/db');
const { authenticate, requireRole } = require('../src/middleware/auth');

test('authentication and roles', async (t) => {
  const guarded = express().get('/admin', authenticate, requireRole('ADMIN'), (req, res) => res.end());
  guarded.use((e, req, res, next) => res.status(e.status || 500).end());
  const servers = [app.listen(0), guarded.listen(0)];
  const [api, admin] = servers.map((s) => `http://localhost:${s.address().port}`);
  const tag = Date.now();
  t.after(async () => {
    await pool.query('DELETE FROM users WHERE email LIKE $1', [`%${tag}@test.local`]);
    servers.forEach((s) => s.close());
    await pool.end();
  });
  const call = async (url, body, token, method = body ? 'POST' : 'GET') => {
    const r = await fetch(url, { method, body: body && JSON.stringify(body),
      headers: { 'Content-Type': 'application/json', ...(token && { Authorization: `Bearer ${token}` }) } });
    return { status: r.status, body: await r.json().catch(() => null) };
  };
  const student = { fullName: 'Test Student', email: `s${tag}@test.local`, password: 'passw0rd1',
    phone: '+254700000000', studentId: `S${tag}`, role: 'ADMIN' };
  const reg = (changes) => call(`${api}/api/auth/register/student`, { ...student, ...changes });

  const created = await reg({});
  assert.strictEqual(created.status, 201);
  assert.strictEqual(created.body.data.user.role, 'STUDENT');
  assert.strictEqual((await reg({ studentId: 'OTHER1' })).status, 409);
  assert.strictEqual((await reg({ email: `x${tag}@test.local` })).status, 409);
  assert.strictEqual((await reg({ email: 'bad' })).status, 400);
  assert.strictEqual((await reg({ password: 'short' })).status, 400);
  const organizer = await call(`${api}/api/auth/register/organizer`,
    { ...student, email: `o${tag}@test.local`, organization: 'Tech Club' });
  assert.strictEqual(organizer.body.data.user.role, 'ORGANIZER');

  const login = (password) => call(`${api}/api/auth/login`, { email: student.email, password });
  assert.strictEqual((await login('wrong-pass1')).status, 401);
  const { token, user } = (await login(student.password)).body.data;
  const me = (tk) => call(`${api}/api/auth/me`, undefined, tk);
  assert.strictEqual((await me(token)).status, 200);
  assert.strictEqual((await me()).status, 401);
  assert.strictEqual((await me('garbage')).status, 401);
  const expired = jwt.sign({ sub: user.id, v: 0, exp: 1 }, process.env.JWT_SECRET);
  assert.strictEqual((await me(expired)).status, 401);
  assert.strictEqual((await call(`${admin}/admin`, undefined, token)).status, 403);
  assert.strictEqual((await call(`${api}/api/auth/logout`, undefined, token, 'POST')).status, 200);
  assert.strictEqual((await me(token)).status, 401);
});
