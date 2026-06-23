const { pool } = require('../config/database');

// CREATE KOT
exports.createKOT = async (req, res) => {
  try {
    const { orderId, items, tableNumber, notes } = req.body;
    const { businessId, userId } = req.user;

    const result = await pool.query(
      `INSERT INTO kitchen_orders (order_id, business_id, table_number, waiter_id, status, notes)
       VALUES ($1, $2, $3, $4, 'pending', $5) RETURNING *`,
      [orderId, businessId, tableNumber || 'N/A', userId, notes || null]
    );

    res.json({ success: true, kot: result.rows[0], message: 'KOT Created!' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET PENDING KOT
exports.getPendingKOT = async (req, res) => {
  try {
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT ko.*, o.order_number, o.grand_total,
        json_agg(json_build_object(
          'name', oi.product_name, 'quantity', oi.quantity, 'notes', oi.kitchen_note
        )) as items
       FROM kitchen_orders ko
       LEFT JOIN orders o ON ko.order_id = o.id
       LEFT JOIN order_items oi ON o.id = oi.order_id
       WHERE ko.business_id = $1 AND ko.status IN ('pending', 'preparing')
       GROUP BY ko.id, o.order_number, o.grand_total
       ORDER BY ko.created_at ASC`,
      [businessId]
    );

    res.json({ success: true, kotList: result.rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// UPDATE KOT STATUS
exports.updateKOTStatus = async (req, res) => {
  try {
    const { kotId } = req.params;
    const { status } = req.body;
    const { businessId } = req.user;

    const result = await pool.query(
      `UPDATE kitchen_orders SET status = $1, 
       completed_at = CASE WHEN $1 = 'completed' THEN NOW() ELSE completed_at END
       WHERE id = $2 AND business_id = $3 RETURNING *`,
      [status, kotId, businessId]
    );

    res.json({ success: true, kot: result.rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};