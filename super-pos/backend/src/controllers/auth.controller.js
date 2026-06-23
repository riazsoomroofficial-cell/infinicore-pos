const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { pool } = require('../config/database');
const { v4: uuidv4 } = require('uuid');

// ============================================
// REGISTER NEW USER
// ============================================
exports.register = async (req, res) => {
  try {
    const { username, password, fullName, email, role, businessName } = req.body;

    // Check if username exists
    const existingUser = await pool.query(
      'SELECT id FROM users WHERE username = $1',
      [username]
    );

    if (existingUser.rows.length > 0) {
      return res.status(400).json({ error: 'Username already exists' });
    }

    // Hash password
    const salt = await bcrypt.genSalt(12);
    const passwordHash = await bcrypt.hash(password, salt);

    // Create business (if new)
    let businessId;
    if (businessName) {
      const business = await pool.query(
        `INSERT INTO businesses (name) VALUES ($1) RETURNING id`,
        [businessName]
      );
      businessId = business.rows[0].id;
    }

    // Create user
    const user = await pool.query(
      `INSERT INTO users (business_id, username, password_hash, full_name, email, role)
       VALUES ($1, $2, $3, $4, $5, $6) RETURNING id, username, full_name, email, role`,
      [businessId, username, passwordHash, fullName, email, role || 'cashier']
    );

    // Generate token
    const token = generateToken(user.rows[0]);

    res.status(201).json({
      success: true,
      token,
      user: user.rows[0]
    });

  } catch (err) {
    console.error('Register error:', err);
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// LOGIN
// ============================================
exports.login = async (req, res) => {
  try {
    const { username, password } = req.body;

    // Find user with business info
    const result = await pool.query(
      `SELECT u.*, b.name as business_name, b.logo_url, b.currency, b.tax_rate
       FROM users u
       LEFT JOIN businesses b ON u.business_id = b.id
       WHERE u.username = $1 AND u.is_active = true`,
      [username]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const user = result.rows[0];

    // Check password
    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    // Update last login
    await pool.query(
      'UPDATE users SET last_login = CURRENT_TIMESTAMP WHERE id = $1',
      [user.id]
    );

    // Generate token
    const token = generateToken(user);

    // Remove sensitive data
    delete user.password_hash;

    res.json({
      success: true,
      token,
      user: {
        id: user.id,
        username: user.username,
        fullName: user.full_name,
        email: user.email,
        role: user.role,
        businessId: user.business_id,
        businessName: user.business_name,
        currency: user.currency,
        taxRate: user.tax_rate
      }
    });

  } catch (err) {
    console.error('Login error:', err);
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// GET CURRENT USER
// ============================================
exports.getMe = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT u.id, u.username, u.full_name, u.email, u.role,
              b.id as business_id, b.name as business_name,
              b.logo_url, b.currency, b.tax_rate
       FROM users u
       LEFT JOIN businesses b ON u.business_id = b.id
       WHERE u.id = $1`,
      [req.user.userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json({
      success: true,
      user: result.rows[0]
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// CHANGE PASSWORD
// ============================================
exports.changePassword = async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    const userId = req.user.userId;

    // Get current password
    const result = await pool.query(
      'SELECT password_hash FROM users WHERE id = $1',
      [userId]
    );

    const isMatch = await bcrypt.compare(currentPassword, result.rows[0].password_hash);
    if (!isMatch) {
      return res.status(400).json({ error: 'Current password is incorrect' });
    }

    // Hash new password
    const salt = await bcrypt.genSalt(12);
    const newHash = await bcrypt.hash(newPassword, salt);

    await pool.query(
      'UPDATE users SET password_hash = $1 WHERE id = $2',
      [newHash, userId]
    );

    res.json({ success: true, message: 'Password changed successfully' });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// LOGOUT
// ============================================
exports.logout = async (req, res) => {
  // JWT is stateless, client should delete token
  res.json({ success: true, message: 'Logged out successfully' });
};

// ============================================
// HELPER: Generate JWT Token
// ============================================
function generateToken(user) {
  return jwt.sign(
    {
      userId: user.id,
      businessId: user.business_id,
      role: user.role
    },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRE || '30d' }
  );
}