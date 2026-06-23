const { pool } = require('../config/database');

exports.createBranch = async (req, res) => {
  try {
    const { name, address, phone } = req.body;
    const { businessId } = req.user;
    const result = await pool.query(
      'INSERT INTO branches (business_id, name, address, phone) VALUES ($1,$2,$3,$4) RETURNING *',
      [businessId, name, address, phone]
    );
    res.json({ success: true, branch: result.rows[0] });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

exports.getBranches = async (req, res) => {
  try {
    const { businessId } = req.user;
    const result = await pool.query('SELECT * FROM branches WHERE business_id = $1 ORDER BY name', [businessId]);
    res.json({ success: true, branches: result.rows });
  } catch (err) { res.status(500).json({ error: err.message }); }
};