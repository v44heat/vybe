const bcrypt = require('bcryptjs');
const pool = require('../src/config/db');

(async () => {
  const { ADMIN_EMAIL: email, ADMIN_PASSWORD: password } = process.env;
  if (!email || !password || password.length < 12) {
    throw new Error('Set ADMIN_EMAIL and ADMIN_PASSWORD (12+ characters) in .env');
  }
  await pool.query(`INSERT INTO users (role_id, full_name, email, password_hash) VALUES (3, 'VYBE Admin', $1, $2)`,
    [email.trim().toLowerCase(), await bcrypt.hash(password, 12)]);
  console.log('Administrator created');
})().catch((e) => { console.error(e.message); process.exitCode = 1; }).finally(() => pool.end());
