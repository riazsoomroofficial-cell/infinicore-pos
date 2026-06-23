const { pool } = require('../config/database');

exports.getCategories = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT DISTINCT c.id, c.name FROM categories c
       JOIN products p ON c.id = p.category_id
       WHERE p.is_active = true ORDER BY c.name`
    );
    res.json({ success: true, categories: result.rows });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

exports.getMenuProducts = async (req, res) => {
  try {
    const { categoryId, search } = req.query;
    let query = `SELECT id, name, description, selling_price, image_url FROM products WHERE is_active = true AND stock_quantity > 0`;
    const params = [];
    if (categoryId) { query += ` AND category_id = $1`; params.push(categoryId); }
    if (search) { query += ` AND name ILIKE $${params.length + 1}`; params.push(`%${search}%`); }
    query += ` ORDER BY name LIMIT 100`;
    const result = await pool.query(query, params);
    res.json({ success: true, products: result.rows });
  } catch (err) { res.status(500).json({ error: err.message }); }
};

exports.placeOnlineOrder = async (req, res) => {
  try {
    const { items, customerName, customerPhone, orderType, address } = req.body;
    const biz = await pool.query('SELECT id FROM businesses LIMIT 1');
    const businessId = biz.rows[0].id;
    const orderNumber = `WEB-${Date.now().toString(36).toUpperCase()}`;
    let subtotal = 0;
    for (const item of items) {
      const prod = await pool.query('SELECT * FROM products WHERE id = $1', [item.productId]);
      subtotal += prod.rows[0].selling_price * item.quantity;
    }
    const result = await pool.query(
      `INSERT INTO orders (business_id, order_number, subtotal, grand_total, payment_method, payment_status, status, order_type, notes)
       VALUES ($1,$2,$3,$4,'cash','unpaid','pending',$5,$6) RETURNING *`,
      [businessId, orderNumber, subtotal, subtotal, orderType || 'takeaway', JSON.stringify({ customerName, customerPhone, address })]
    );
    res.json({ success: true, order: result.rows[0], message: 'Order placed!' });
  } catch (err) { res.status(500).json({ error: err.message }); }
};