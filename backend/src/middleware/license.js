const { pool } = require('../config/database');

exports.checkLicense = async (req, res, next) => {
  try {
    const { businessId } = req.user;
    
    const result = await pool.query(
      `SELECT * FROM licenses WHERE business_id = $1 AND is_active = true AND end_date >= CURRENT_DATE`,
      [businessId]
    );

    if (result.rows.length === 0) {
      return res.status(403).json({ 
        error: 'License expired or not found. Please contact your administrator.',
        code: 'LICENSE_EXPIRED'
      });
    }

    next();
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};