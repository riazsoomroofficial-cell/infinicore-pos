const { pool } = require('../config/database');
const bcrypt = require('bcryptjs');

// CREATE USER (Client Admin ke liye)
exports.createUser = async (req, res) => {
  try {
    const { username, password, fullName, role, email, phone } = req.body;
    const { businessId } = req.user;

    const exist = await pool.query('SELECT id FROM users WHERE username = $1', [username]);
    if (exist.rows.length > 0) return res.status(400).json({ error: 'Username exists' });

    const salt = await bcrypt.genSalt(10);
    const hash = await bcrypt.hash(password, salt);

    const result = await pool.query(
      `INSERT INTO users (business_id, username, password_hash, full_name, role, email)
       VALUES ($1,$2,$3,$4,$5,$6) RETURNING id, username, full_name, role`,
      [businessId, username, hash, fullName, role || 'cashier', email || null]
    );

    res.json({ success: true, user: result.rows[0] });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// GET ALL USERS OF BUSINESS
exports.getUsers = async (req, res) => {
  try {
    const { businessId } = req.user;
    const result = await pool.query(
      'SELECT id, username, full_name, role, email, is_active, last_login, created_at FROM users WHERE business_id = $1 ORDER BY created_at DESC',
      [businessId]
    );
    res.json({ success: true, users: result.rows });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// TOGGLE USER ACTIVE
exports.toggleUser = async (req, res) => {
  try {
    const { userId } = req.params;
    const user = await pool.query('SELECT is_active FROM users WHERE id = $1', [userId]);
    await pool.query('UPDATE users SET is_active = $1 WHERE id = $2', [!user.rows[0].is_active, userId]);
    res.json({ success: true, is_active: !user.rows[0].is_active });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// RESET USER PASSWORD
exports.resetPassword = async (req, res) => {
  try {
    const { userId, newPassword } = req.body;
    const salt = await bcrypt.genSalt(10);
    const hash = await bcrypt.hash(newPassword, salt);
    await pool.query('UPDATE users SET password_hash = $1 WHERE id = $2', [hash, userId]);
    res.json({ success: true, message: 'Password reset!' });
  } catch (err) { res.status(500).json({ error: err.message }); }
};