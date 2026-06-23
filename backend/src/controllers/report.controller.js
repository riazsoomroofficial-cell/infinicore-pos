const { pool } = require('../config/database');

// TODAY'S DASHBOARD
exports.getDashboard = async (req, res) => {
  try {
    const { businessId } = req.user;

    // Today's sales
    const sales = await pool.query(
      `SELECT 
        COUNT(*) as total_orders,
        COALESCE(SUM(grand_total), 0) as total_sales,
        COALESCE(SUM(discount_amount), 0) as total_discount,
        COALESCE(SUM(tax_amount), 0) as total_tax,
        COALESCE(AVG(grand_total), 0) as avg_order_value
       FROM orders 
       WHERE business_id = $1 AND DATE(created_at) = CURRENT_DATE`,
      [businessId]
    );

    // Payment breakdown
    const payments = await pool.query(
      `SELECT payment_method, COUNT(*) as count, SUM(amount) as total
       FROM payments 
       WHERE business_id = $1 AND DATE(created_at) = CURRENT_DATE
       GROUP BY payment_method`,
      [businessId]
    );

    // Low stock products
    const lowStock = await pool.query(
      `SELECT COUNT(*) as count FROM products 
       WHERE business_id = $1 AND stock_quantity <= low_stock_alert AND is_active = true`,
      [businessId]
    );

    // Total products
    const products = await pool.query(
      `SELECT COUNT(*) as total FROM products WHERE business_id = $1 AND is_active = true`,
      [businessId]
    );

    // Total customers
    const customers = await pool.query(
      `SELECT COUNT(*) as total FROM customers WHERE business_id = $1`,
      [businessId]
    );

    // Today's top products
    const topProducts = await pool.query(
      `SELECT oi.product_name, SUM(oi.quantity) as total_qty, SUM(oi.total_price) as total_sales
       FROM order_items oi
       JOIN orders o ON oi.order_id = o.id
       WHERE o.business_id = $1 AND DATE(o.created_at) = CURRENT_DATE
       GROUP BY oi.product_name
       ORDER BY total_sales DESC LIMIT 10`,
      [businessId]
    );

    res.json({
      success: true,
      dashboard: {
        todaySales: sales.rows[0],
        paymentBreakdown: payments.rows,
        lowStockCount: parseInt(lowStock.rows[0].count),
        totalProducts: parseInt(products.rows[0].total),
        totalCustomers: parseInt(customers.rows[0].total),
        topProducts: topProducts.rows
      }
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// SALES REPORT (Date range)
exports.getSalesReport = async (req, res) => {
  try {
    const { businessId } = req.user;
    const { startDate, endDate } = req.query;

    const start = startDate || new Date().toISOString().split('T')[0];
    const end = endDate || new Date().toISOString().split('T')[0];

    const result = await pool.query(
      `SELECT 
        DATE(created_at) as date,
        COUNT(*) as orders,
        SUM(grand_total) as total_sales,
        SUM(discount_amount) as discounts,
        SUM(tax_amount) as tax,
        AVG(grand_total) as avg_order
       FROM orders
       WHERE business_id = $1 
         AND DATE(created_at) BETWEEN $2 AND $3
       GROUP BY DATE(created_at)
       ORDER BY date DESC`,
      [businessId, start, end]
    );

    const summary = await pool.query(
      `SELECT 
        COUNT(*) as total_orders,
        COALESCE(SUM(grand_total), 0) as total_sales,
        COALESCE(SUM(discount_amount), 0) as total_discount,
        COALESCE(SUM(tax_amount), 0) as total_tax
       FROM orders
       WHERE business_id = $1 
         AND DATE(created_at) BETWEEN $2 AND $3`,
      [businessId, start, end]
    );

    res.json({
      success: true,
      period: { startDate: start, endDate: end },
      summary: summary.rows[0],
      dailyData: result.rows
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// INVENTORY REPORT
exports.getInventoryReport = async (req, res) => {
  try {
    const { businessId } = req.user;

    const lowStock = await pool.query(
      `SELECT * FROM products 
       WHERE business_id = $1 AND stock_quantity <= low_stock_alert AND is_active = true
       ORDER BY stock_quantity ASC`,
      [businessId]
    );

    const outOfStock = await pool.query(
      `SELECT COUNT(*) as count FROM products 
       WHERE business_id = $1 AND stock_quantity = 0 AND is_active = true`,
      [businessId]
    );

    const totalValue = await pool.query(
      `SELECT 
        COUNT(*) as total_products,
        SUM(stock_quantity) as total_stock,
        SUM(cost_price * stock_quantity) as inventory_value
       FROM products WHERE business_id = $1 AND is_active = true`,
      [businessId]
    );

    res.json({
      success: true,
      lowStockProducts: lowStock.rows,
      outOfStockCount: parseInt(outOfStock.rows[0].count),
      inventorySummary: totalValue.rows[0]
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};