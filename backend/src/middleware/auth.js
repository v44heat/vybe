const jwt = require('jsonwebtoken');
const pool = require('../config/db');
const fail = require('../fail');

async function authenticate(req, res, next) {
  const [scheme, token] = (req.headers.authorization || '').split(' ');
  let claims;
  try {
    if (scheme !== 'Bearer') throw new Error();
    claims = jwt.verify(token, process.env.JWT_SECRET, { algorithms: ['HS256'] });
  } catch {
    throw fail(401, 'Please log in again.');
  }
  const { rows: [user] } = await pool.query(
    `SELECT u.id, u.full_name, u.email, r.name AS role FROM users u JOIN roles r ON r.id = u.role_id
     WHERE u.id = $1 AND u.token_version = $2 AND u.is_active`, [claims.sub, claims.v]);
  if (!user) throw fail(401, 'Please log in again.');
  req.user = user;
  next();
}

const requireRole = (...roles) => (req, res, next) => {
  if (!roles.includes(req.user.role)) throw fail(403, 'You do not have access to this.');
  next();
};

module.exports = { authenticate, requireRole };
