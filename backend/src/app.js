const express = require('express');
const morgan = require('morgan');
const pool = require('./config/db');

const app = express();
app.use(express.json({ limit: '100kb' }));
app.use(morgan('dev'));
app.use('/api/auth', require('./routes/auth'));
app.get('/api/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ success: true, data: { service: 'VYBE API', database: 'connected' } });
  } catch (e) {
    console.error(e.message);
    res.status(503).json({ success: false, message: 'Database unavailable.' });
  }
});
app.use((req, res) => res.status(404).json({ success: false, message: 'Route not found.' }));
app.use((err, req, res, next) => {
  const status = err.status || 500;
  if (status === 500) console.error(err);
  res.status(status).json({ success: false, message: status === 500 ? 'Something went wrong.' : err.message });
});
module.exports = app;
