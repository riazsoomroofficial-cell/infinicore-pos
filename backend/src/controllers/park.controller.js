const { pool } = require('../config/database');

// PARK ORDER (Hold)
exports.parkOrder = async (req, res) => {
  try {
    const { label, cartData } = req.body;
    const { businessId, userId } = req.user;

    const result = await pool.query(
      `INSERT INTO parked_orders (business_id, cashier_id, park_label, order_data)
       VALUES ($1, $2, $3, $4) RETURNING *`,
      [businessId, userId, label || 'Parked', JSON.stringify(cartData)]
    );

    res.json({ success: true, message: 'Order parked!', parked: result.rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET PARKED ORDERS
exports.getParkedOrders = async (req, res) => {
  try {
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT * FROM parked_orders WHERE business_id = $1 ORDER BY created_at DESC LIMIT 20`,
      [businessId]
    );

    res.json({ success: true, orders: result.rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// RESUME PARKED ORDER
exports.resumeParkedOrder = async (req, res) => {
  try {
    const { parkId } = req.params;
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT * FROM parked_orders WHERE id = $1 AND business_id = $2`,
      [parkId, businessId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Parked order not found' });
    }

    // Delete from parked
    await pool.query('DELETE FROM parked_orders WHERE id = $1', [parkId]);

    res.json({ success: true, order: result.rows[0].order_data });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// DELETE PARKED ORDER
exports.deleteParkedOrder = async (req, res) => {
  try {
    const { parkId } = req.params;
    const { businessId } = req.user;

    await pool.query(
      'DELETE FROM parked_orders WHERE id = $1 AND business_id = $2',
      [parkId, businessId]
    );

    res.json({ success: true, message: 'Parked order deleted' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};