const { pool } = require('../config/database');

// ADD STOCK (Stock In)
exports.addStock = async (req, res) => {
  try {
    const { productId, quantity, notes } = req.body;
    const { businessId, userId } = req.user;

    const product = await pool.query(
      'SELECT * FROM products WHERE id = $1 AND business_id = $2',
      [productId, businessId]
    );
    if (product.rows.length === 0) return res.status(404).json({ error: 'Product not found' });

    await pool.query(
      'UPDATE products SET stock_quantity = stock_quantity + $1, updated_at = NOW() WHERE id = $2',
      [quantity, productId]
    );

    await pool.query(
      `INSERT INTO inventory_transactions (business_id, product_id, type, quantity, notes, created_by)
       VALUES ($1, $2, 'stock_in', $3, $4, $5)`,
      [businessId, productId, quantity, notes || 'Manual stock in', userId]
    );

    res.json({ success: true, message: `Added ${quantity} stock!` });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// REMOVE STOCK (Stock Out / Damage)
exports.removeStock = async (req, res) => {
  try {
    const { productId, quantity, notes, type } = req.body;
    const { businessId, userId } = req.user;

    const product = await pool.query(
      'SELECT * FROM products WHERE id = $1 AND business_id = $2',
      [productId, businessId]
    );
    if (product.rows.length === 0) return res.status(404).json({ error: 'Product not found' });

    await pool.query(
      'UPDATE products SET stock_quantity = stock_quantity - $1, updated_at = NOW() WHERE id = $2',
      [quantity, productId]
    );

    await pool.query(
      `INSERT INTO inventory_transactions (business_id, product_id, type, quantity, notes, created_by)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [businessId, productId, type || 'stock_out', quantity, notes || 'Manual stock out', userId]
    );

    res.json({ success: true, message: `Removed ${quantity} stock!` });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// STOCK ADJUSTMENT (Set exact quantity)
exports.adjustStock = async (req, res) => {
  try {
    const { productId, newQuantity, notes } = req.body;
    const { businessId, userId } = req.user;

    const product = await pool.query(
      'SELECT * FROM products WHERE id = $1 AND business_id = $2',
      [productId, businessId]
    );
    if (product.rows.length === 0) return res.status(404).json({ error: 'Product not found' });

    const diff = newQuantity - product.rows[0].stock_quantity;

    await pool.query(
      'UPDATE products SET stock_quantity = $1, updated_at = NOW() WHERE id = $2',
      [newQuantity, productId]
    );

    await pool.query(
      `INSERT INTO inventory_transactions (business_id, product_id, type, quantity, notes, created_by)
       VALUES ($1, $2, 'adjustment', $3, $4, $5)`,
      [businessId, productId, diff, notes || 'Stock adjustment', userId]
    );

    res.json({ success: true, message: `Stock adjusted to ${newQuantity}!` });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET STOCK HISTORY
exports.getStockHistory = async (req, res) => {
  try {
    const { productId } = req.params;
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT it.*, p.name as product_name, u.full_name as created_by_name
       FROM inventory_transactions it
       LEFT JOIN products p ON it.product_id = p.id
       LEFT JOIN users u ON it.created_by = u.id
       WHERE it.business_id = $1 AND it.product_id = $2
       ORDER BY it.created_at DESC LIMIT 50`,
      [businessId, productId]
    );

    res.json({ success: true, history: result.rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET LOW STOCK PRODUCTS
exports.getLowStock = async (req, res) => {
  try {
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT * FROM products 
       WHERE business_id = $1 AND stock_quantity <= low_stock_alert AND is_active = true
       ORDER BY stock_quantity ASC`,
      [businessId]
    );

    res.json({ success: true, lowStock: result.rows });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};