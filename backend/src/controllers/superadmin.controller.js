const { pool } = require('../config/database');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');

// LOGIN
exports.login = async (req, res) => {
  try {
    const { username, password } = req.body;
    const result = await pool.query('SELECT * FROM super_admins WHERE username = $1', [username]);
    if (result.rows.length === 0) return res.status(401).json({ error: 'Invalid credentials' });
    
    const admin = result.rows[0];
    const match = await bcrypt.compare(password, admin.password_hash);
    if (!match) return res.status(401).json({ error: 'Invalid credentials' });

    const token = jwt.sign({ superAdminId: admin.id, role: 'super_admin' }, process.env.JWT_SECRET, { expiresIn: '30d' });
    res.json({ success: true, token, admin: { id: admin.id, username: admin.username, fullName: admin.full_name } });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// GET ALL BUSINESSES
exports.getBusinesses = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT b.*, l.license_key, l.plan_type, l.start_date, l.end_date, l.max_branches, l.max_users
       FROM businesses b LEFT JOIN licenses l ON b.id = l.business_id ORDER BY b.created_at DESC`
    );
    res.json({ success: true, businesses: result.rows });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// CREATE LICENSE
exports.createLicense = async (req, res) => {
  try {
    const { businessId, planType, maxBranches, maxUsers, durationDays } = req.body;
    const licenseKey = 'POS-' + crypto.randomBytes(4).toString('hex').toUpperCase() + '-' + Date.now().toString(36).toUpperCase();
    const endDate = new Date();
    endDate.setDate(endDate.getDate() + (durationDays || 30));

    const result = await pool.query(
      `INSERT INTO licenses (business_id, license_key, plan_type, start_date, end_date, max_branches, max_users)
       VALUES ($1, $2, $3, CURRENT_DATE, $4, $5, $6) RETURNING *`,
      [businessId, licenseKey, planType || 'monthly', endDate, maxBranches || 1, maxUsers || 5]
    );

    res.json({ success: true, license: result.rows[0] });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// TOGGLE BUSINESS ACTIVE
exports.toggleBusiness = async (req, res) => {
  try {
    const { businessId } = req.params;
    const biz = await pool.query('SELECT is_active FROM businesses WHERE id = $1', [businessId]);
    const newStatus = !biz.rows[0].is_active;
    await pool.query('UPDATE businesses SET is_active = $1 WHERE id = $2', [newStatus, businessId]);
    res.json({ success: true, is_active: newStatus });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

// GET DASHBOARD
exports.getDashboard = async (req, res) => {
  try {
    const totalBiz = await pool.query('SELECT COUNT(*) FROM businesses');
    const activeLicenses = await pool.query("SELECT COUNT(*) FROM licenses WHERE is_active = true AND end_date >= CURRENT_DATE");
    const expiredLicenses = await pool.query("SELECT COUNT(*) FROM licenses WHERE end_date < CURRENT_DATE");
    res.json({
      success: true,
      totalBusinesses: parseInt(totalBiz.rows[0].count),
      activeLicenses: parseInt(activeLicenses.rows[0].count),
      expiredLicenses: parseInt(expiredLicenses.rows[0].count)
    });
  } catch (err) { res.status(500).json({ error: err.message }); }
};