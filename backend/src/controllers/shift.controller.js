const { pool } = require('../config/database');

exports.getShiftSummary = async (req, res) => {
  try {
    const { businessId, userId } = req.user;

    // Today's sales by current user
    const sales = await pool.query(
      `SELECT COUNT(*) as total_orders, COALESCE(SUM(grand_total),0) as total_sales,
              COALESCE(SUM(discount_amount),0) as total_discount,
              COALESCE(SUM(tax_amount),0) as total_tax
       FROM orders WHERE business_id = $1 AND cashier_id = $2 AND DATE(created_at) = CURRENT_DATE`,
      [businessId, userId]
    );

    // Payment breakdown
    const payments = await pool.query(
      `SELECT payment_method, COUNT(*) as count, COALESCE(SUM(amount),0) as total
       FROM payments WHERE business_id = $1 AND DATE(created_at) = CURRENT_DATE
       GROUP BY payment_method`,
      [businessId]
    );

    res.json({
      success: true,
      summary: sales.rows[0],
      paymentBreakdown: payments.rows
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};