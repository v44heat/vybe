const router = require('express').Router();
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { z } = require('zod');
const { rateLimit } = require('express-rate-limit');
const pool = require('../config/db');
const fail = require('../fail');
const { authenticate } = require('../middleware/auth');

if ((process.env.JWT_SECRET || '').length < 32) throw new Error('JWT_SECRET must be at least 32 characters');

const text = (label) => z.string(`${label} is required.`).trim().min(2, `${label} is required.`).max(120);
const email = z.string().trim().toLowerCase().pipe(z.email('Enter a valid email address.'));
const password = z.string().min(8, 'Password needs at least 8 characters.').max(72)
  .regex(/(?=.*[A-Za-z])(?=.*\d)/, 'Password needs a letter and a number.');
const base = { fullName: text('Full name'), email, password,
  phone: z.string().trim().regex(/^\+?\d{9,15}$/, 'Enter a valid phone number.') };
const schemas = {
  student: z.object({ ...base, studentId: text('Student ID').transform((s) => s.toUpperCase()) }),
  organizer: z.object({ ...base, organization: text('Organization') }),
};
const parse = (schema, body) => {
  const r = schema.safeParse(body || {});
  if (!r.success) throw fail(400, r.error.issues[0].message);
  return r.data;
};
const session = (u) => ({
  token: jwt.sign({ sub: u.id, v: u.token_version }, process.env.JWT_SECRET, { expiresIn: '8h' }),
  user: { id: u.id, full_name: u.full_name, email: u.email, role: u.role },
});

router.use(['/login', '/register'], rateLimit({ windowMs: 15 * 60000, limit: 50,
  message: { success: false, message: 'Too many attempts. Try again in 15 minutes.' } }));

for (const [kind, roleId] of [['student', 1], ['organizer', 2]]) {
  router.post(`/register/${kind}`, async (req, res) => {
    const d = parse(schemas[kind], req.body);
    const domain = process.env.UNIVERSITY_EMAIL_DOMAIN;
    if (kind === 'student' && domain && !d.email.endsWith(`@${domain.toLowerCase()}`)) {
      throw fail(400, `Use your @${domain} email address.`);
    }
    try {
      const { rows: [u] } = await pool.query(
        `INSERT INTO users (role_id, full_name, email, phone, student_id, organization, password_hash)
         VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING id, full_name, email, token_version`,
        [roleId, d.fullName, d.email, d.phone, d.studentId, d.organization, await bcrypt.hash(d.password, 12)]);
      res.status(201).json({ success: true, data: session({ ...u, role: kind.toUpperCase() }) });
    } catch (e) {
      if (e.code !== '23505') throw e;
      throw fail(409, e.constraint === 'users_email_key'
        ? 'That email is already registered.' : 'That student ID is already registered.');
    }
  });
}

const dummyHash = bcrypt.hashSync('not-a-real-password', 12);
router.post('/login', async (req, res) => {
  const d = parse(z.object({ email, password: z.string().min(1, 'Enter your password.').max(72) }), req.body);
  const { rows: [u] } = await pool.query(
    `SELECT u.*, r.name AS role FROM users u JOIN roles r ON r.id = u.role_id WHERE lower(u.email) = $1`, [d.email]);
  const ok = await bcrypt.compare(d.password, u ? u.password_hash : dummyHash);
  if (!u || !ok || !u.is_active) throw fail(401, 'Incorrect email or password.');
  res.json({ success: true, data: session(u) });
});

router.get('/me', authenticate, (req, res) => res.json({ success: true, data: req.user }));

// Ends every session for this account
router.post('/logout', authenticate, async (req, res) => {
  await pool.query('UPDATE users SET token_version = token_version + 1 WHERE id = $1', [req.user.id]);
  res.json({ success: true, data: null });
});

module.exports = router;
