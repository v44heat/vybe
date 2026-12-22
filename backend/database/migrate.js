const fs = require('fs');
const path = require('path');
const pool = require('../src/config/db');

(async () => {
  const db = await pool.connect();
  try {
    await db.query('CREATE TABLE IF NOT EXISTS schema_migrations (name text PRIMARY KEY)');
    const dir = path.join(__dirname, 'migrations');
    for (const name of fs.readdirSync(dir).sort()) {
      if ((await db.query('SELECT 1 FROM schema_migrations WHERE name=$1', [name])).rowCount) continue;
      await db.query('BEGIN');
      await db.query(fs.readFileSync(path.join(dir, name), 'utf8'));
      await db.query('INSERT INTO schema_migrations VALUES ($1)', [name]);
      await db.query('COMMIT');
      console.log('Applied', name);
    }
  } catch (e) {
    await db.query('ROLLBACK').catch(() => {});
    console.error(e.message);
    process.exitCode = 1;
  } finally {
    db.release();
    await pool.end();
  }
})();
