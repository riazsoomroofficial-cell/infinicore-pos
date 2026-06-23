const express = require('express');
const router = express.Router();
const ExcelJS = require('exceljs');
const { pool } = require('../config/database');
const { authenticate } = require('../middleware/auth');

router.use(authenticate);

router.get('/sales', async (req, res) => {
  try {
    const { businessId } = req.user;
    const { startDate, endDate } = req.query;

    let query = `SELECT o.order_number, o.created_at, o.subtotal, o.discount_amount, o.tax_amount, o.grand_total, o.payment_method, o.payment_status, u.full_name as cashier FROM orders o LEFT JOIN users u ON o.cashier_id = u.id WHERE o.business_id = $1`;
    const params = [businessId];

    if (startDate && endDate) {
      query += ` AND DATE(o.created_at) BETWEEN $2 AND $3`;
      params.push(startDate, endDate);
    }

    query += ` ORDER BY o.created_at DESC LIMIT 500`;

    const result = await pool.query(query, params);

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Sales Report');

    sheet.columns = [
      { header: 'Order #', key: 'order_number', width: 20 },
      { header: 'Date', key: 'created_at', width: 20 },
      { header: 'Subtotal', key: 'subtotal', width: 12 },
      { header: 'Discount', key: 'discount_amount', width: 12 },
      { header: 'Tax', key: 'tax_amount', width: 12 },
      { header: 'Total', key: 'grand_total', width: 12 },
      { header: 'Payment', key: 'payment_method', width: 12 },
      { header: 'Status', key: 'payment_status', width: 12 },
      { header: 'Cashier', key: 'cashier', width: 15 },
    ];

    result.rows.forEach(row => sheet.addRow(row));

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', 'attachment; filename=sales-report.xlsx');

    await workbook.xlsx.write(res);
    res.end();
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

router.get('/products', async (req, res) => {
  try {
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT p.sku, p.name, p.selling_price, p.cost_price, p.stock_quantity, p.low_stock_alert, c.name as category FROM products p LEFT JOIN categories c ON p.category_id = c.id WHERE p.business_id = $1 AND p.is_active = true ORDER BY p.name`,
      [businessId]
    );

    const workbook = new ExcelJS.Workbook();
    const sheet = workbook.addWorksheet('Products');

    sheet.columns = [
      { header: 'SKU', key: 'sku', width: 15 },
      { header: 'Name', key: 'name', width: 30 },
      { header: 'Selling Price', key: 'selling_price', width: 12 },
      { header: 'Cost Price', key: 'cost_price', width: 12 },
      { header: 'Stock', key: 'stock_quantity', width: 10 },
      { header: 'Low Stock Alert', key: 'low_stock_alert', width: 10 },
      { header: 'Category', key: 'category', width: 15 },
    ];

    result.rows.forEach(row => sheet.addRow(row));

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', 'attachment; filename=products.xlsx');

    await workbook.xlsx.write(res);
    res.end();
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;