const { pool } = require('../config/database');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

// LOGIN
exports.login = async (req, res) => {
  try {
    const { username, password } = req.body;
    const result = await pool.query('SELECT * FROM developer_master WHERE username = $1', [username]);
    if (result.rows.length === 0) return res.status(401).json({ error: 'Invalid credentials' });
    const dev = result.rows[0];
    const match = await bcrypt.compare(password, dev.password_hash);
    if (!match) return res.status(401).json({ error: 'Invalid credentials' });
    const token = jwt.sign({ devId: dev.id, role: 'developer' }, process.env.JWT_SECRET, { expiresIn: '30d' });
    res.json({ success: true, token, dev: { id: dev.id, username: dev.username, fullName: dev.full_name } });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// GET ALL BUSINESSES WITH PLAN INFO
exports.getAllBusinesses = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT b.*, sp.name as plan_name, sp.max_branches, sp.max_users,
              l.license_key, l.end_date as license_expiry
       FROM businesses b
       LEFT JOIN saas_plans sp ON b.plan_id = sp.id
       LEFT JOIN licenses l ON b.id = l.business_id
       ORDER BY b.created_at DESC`
    );
    res.json({ success: true, businesses: result.rows });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// UPDATE BUSINESS PLAN
exports.updateBusinessPlan = async (req, res) => {
  try {
    const { businessId, planId } = req.body;
    await pool.query('UPDATE businesses SET plan_id = $1 WHERE id = $2', [planId, businessId]);
    res.json({ success: true, message: 'Plan updated!' });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// TOGGLE BUSINESS FEATURE
exports.toggleFeature = async (req, res) => {
  try {
    const { businessId, feature } = req.body;
    const biz = await pool.query('SELECT features FROM businesses WHERE id = $1', [businessId]);
    let features = biz.rows[0].features || {};
    features[feature] = !features[feature];
    await pool.query('UPDATE businesses SET features = $1 WHERE id = $2', [JSON.stringify(features), businessId]);
    res.json({ success: true, features });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// GET SAAS PLANS
exports.getPlans = async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM saas_plans ORDER BY price_monthly');
    res.json({ success: true, plans: result.rows });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// RESET USER PASSWORD
exports.resetUserPassword = async (req, res) => {
  try {
    const { userId, newPassword } = req.body;
    const salt = await bcrypt.genSalt(10);
    const hash = await bcrypt.hash(newPassword, salt);
    await pool.query('UPDATE users SET password_hash = $1 WHERE id = $2', [hash, userId]);
    res.json({ success: true, message: 'Password reset!' });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// GET DATABASE STATS
exports.getDatabaseStats = async (req, res) => {
  try {
    const businesses = await pool.query('SELECT COUNT(*) FROM businesses');
    const users = await pool.query('SELECT COUNT(*) FROM users');
    const orders = await pool.query('SELECT COUNT(*) FROM orders');
    const products = await pool.query('SELECT COUNT(*) FROM products');
    const dbSize = await pool.query("SELECT pg_database_size('pos_professional') as size");
    
    res.json({
      success: true,
      stats: {
        businesses: parseInt(businesses.rows[0].count),
        users: parseInt(users.rows[0].count),
        orders: parseInt(orders.rows[0].count),
        products: parseInt(products.rows[0].count),
        dbSizeMB: Math.round(parseInt(dbSize.rows[0].size) / 1024 / 1024)
      }
    });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// LOGIN AS ANY BUSINESS
exports.loginAsBusiness = async (req, res) => {
  try {
    const { businessId } = req.body;
    const user = await pool.query('SELECT * FROM users WHERE business_id = $1 AND role = $2 LIMIT 1', [businessId, 'admin']);
    if (user.rows.length === 0) return res.status(404).json({ error: 'No admin user found' });
    const u = user.rows[0];
    const token = jwt.sign({ userId: u.id, businessId: u.business_id, role: u.role }, process.env.JWT_SECRET, { expiresIn: '30d' });
    res.json({ success: true, token, user: { id: u.id, username: u.username, fullName: u.full_name, role: u.role, businessId: u.business_id } });
  } catch (err) { res.status(500).json({ error: err.message }); }
};