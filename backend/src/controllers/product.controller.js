const { pool } = require('../config/database');
const { v4: uuidv4 } = require('uuid');

// ============================================
// CREATE PRODUCT
// ============================================
exports.createProduct = async (req, res) => {
  try {
    const { 
      name, sku, barcode, description, 
      costPrice, sellingPrice, categoryId,
      stockQuantity, lowStockAlert, taxRate 
    } = req.body;
    
    const { businessId } = req.user;

    // Check if SKU exists
    if (sku) {
      const exist = await pool.query(
        'SELECT id FROM products WHERE business_id = $1 AND sku = $2',
        [businessId, sku]
      );
      if (exist.rows.length > 0) {
        return res.status(400).json({ error: 'SKU already exists' });
      }
    }

    // Auto-generate SKU if not provided
    const productSku = sku || `SKU-${Date.now()}`;

    const result = await pool.query(
      `INSERT INTO products (
        business_id, category_id, sku, barcode, name, description,
        cost_price, selling_price, tax_rate, stock_quantity, low_stock_alert
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
      RETURNING *`,
      [
        businessId, categoryId || null, productSku, barcode || null,
        name, description || null, costPrice || 0, sellingPrice,
        taxRate || 0, stockQuantity || 0, lowStockAlert || 10
      ]
    );

    res.status(201).json({
      success: true,
      message: 'Product created successfully',
      product: result.rows[0]
    });

  } catch (err) {
    console.error('Create product error:', err);
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// GET ALL PRODUCTS (With Search & Pagination)
// ============================================
exports.getProducts = async (req, res) => {
  try {
    const { businessId } = req.user;
    const { 
      search, categoryId, page = 1, limit = 50,
      lowStock, isActive 
    } = req.query;

    let query = `
      SELECT p.*, c.name as category_name
      FROM products p
      LEFT JOIN categories c ON p.category_id = c.id
      WHERE p.business_id = $1
    `;
    
    const params = [businessId];
    let paramCount = 2;

    // Search filter
    if (search) {
      query += ` AND (p.name ILIKE $${paramCount} OR p.sku ILIKE $${paramCount} OR p.barcode ILIKE $${paramCount})`;
      params.push(`%${search}%`);
      paramCount++;
    }

    // Category filter
    if (categoryId) {
      query += ` AND p.category_id = $${paramCount}`;
      params.push(categoryId);
      paramCount++;
    }

    // Low stock filter
    if (lowStock === 'true') {
      query += ` AND p.stock_quantity <= p.low_stock_alert`;
    }

    // Active filter
    if (isActive === 'false') {
      query += ` AND p.is_active = false`;
    } else {
      query += ` AND p.is_active = true`;
    }

    // Count total
    const countQuery = query.replace('SELECT p.*, c.name as category_name', 'SELECT COUNT(*)');
    const countResult = await pool.query(countQuery, params);
    const total = parseInt(countResult.rows[0].count);

    // Pagination
    const offset = (page - 1) * limit;
    query += ` ORDER BY p.created_at DESC LIMIT $${paramCount} OFFSET $${paramCount + 1}`;
    params.push(limit, offset);

    const result = await pool.query(query, params);

    res.json({
      success: true,
      total,
      page: parseInt(page),
      limit: parseInt(limit),
      totalPages: Math.ceil(total / limit),
      products: result.rows
    });

  } catch (err) {
    console.error('Get products error:', err);
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// GET SINGLE PRODUCT BY ID
// ============================================
exports.getProductById = async (req, res) => {
  try {
    const { id } = req.params;
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT p.*, c.name as category_name
       FROM products p
       LEFT JOIN categories c ON p.category_id = c.id
       WHERE p.id = $1 AND p.business_id = $2`,
      [id, businessId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    res.json({
      success: true,
      product: result.rows[0]
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// GET PRODUCT BY BARCODE
// ============================================
exports.getByBarcode = async (req, res) => {
  try {
    const { barcode } = req.params;
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT * FROM products 
       WHERE business_id = $1 AND barcode = $2 AND is_active = true`,
      [businessId, barcode]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    res.json({
      success: true,
      product: result.rows[0]
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// UPDATE PRODUCT
// ============================================
exports.updateProduct = async (req, res) => {
  try {
    const { id } = req.params;
    const { businessId } = req.user;
    const updates = req.body;

    // Check product exists
    const exist = await pool.query(
      'SELECT * FROM products WHERE id = $1 AND business_id = $2',
      [id, businessId]
    );

    if (exist.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    // Build dynamic update query
    const allowedFields = [
      'name', 'sku', 'barcode', 'description', 'category_id',
      'cost_price', 'selling_price', 'tax_rate', 
      'stock_quantity', 'low_stock_alert', 'is_active'
    ];
    
    const setClauses = [];
    const values = [];
    let paramCount = 1;

    for (const field of allowedFields) {
      if (updates[field] !== undefined) {
        setClauses.push(`${field} = $${paramCount}`);
        values.push(updates[field]);
        paramCount++;
      }
    }

    if (setClauses.length === 0) {
      return res.status(400).json({ error: 'No valid fields to update' });
    }

    // Add updated_at
    setClauses.push(`updated_at = CURRENT_TIMESTAMP`);

    values.push(id, businessId);

    const query = `
      UPDATE products 
      SET ${setClauses.join(', ')}
      WHERE id = $${paramCount} AND business_id = $${paramCount + 1}
      RETURNING *
    `;

    const result = await pool.query(query, values);

    res.json({
      success: true,
      message: 'Product updated successfully',
      product: result.rows[0]
    });

  } catch (err) {
    console.error('Update product error:', err);
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// DELETE PRODUCT (Soft Delete)
// ============================================
exports.deleteProduct = async (req, res) => {
  try {
    const { id } = req.params;
    const { businessId } = req.user;

    const result = await pool.query(
      `UPDATE products SET is_active = false, updated_at = CURRENT_TIMESTAMP
       WHERE id = $1 AND business_id = $2 RETURNING id, name`,
      [id, businessId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    res.json({
      success: true,
      message: 'Product deactivated successfully'
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// QUICK SEARCH (For POS Billing)
// ============================================
exports.quickSearch = async (req, res) => {
  try {
    const { q } = req.query;
    const { businessId } = req.user;

    if (!q || q.length < 1) {
      return res.json({ success: true, products: [] });
    }

    const result = await pool.query(
      `SELECT id, name, sku, barcode, selling_price, stock_quantity, image_url
       FROM products
       WHERE business_id = $1 
         AND is_active = true
         AND stock_quantity > 0
         AND (name ILIKE $2 OR sku ILIKE $2 OR barcode ILIKE $2)
       ORDER BY name
       LIMIT 20`,
      [businessId, `%${q}%`]
    );

    res.json({
      success: true,
      count: result.rows.length,
      products: result.rows
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};