const { pool } = require('../config/database');

// CREATE CUSTOMER
exports.createCustomer = async (req, res) => {
  try {
    const { firstName, lastName, phone, email, address } = req.body;
    const { businessId } = req.user;

    // Check duplicate phone
    if (phone) {
      const exist = await pool.query(
        'SELECT id FROM customers WHERE business_id = $1 AND phone = $2',
        [businessId, phone]
      );
      if (exist.rows.length > 0) {
        return res.status(400).json({ error: 'Customer with this phone already exists' });
      }
    }

    const result = await pool.query(
      `INSERT INTO customers (business_id, first_name, last_name, phone, email, address)
       VALUES ($1, $2, $3, $4, $5, $6) RETURNING *`,
      [businessId, firstName, lastName || '', phone, email || null, address || null]
    );

    res.status(201).json({
      success: true,
      message: 'Customer created!',
      customer: result.rows[0]
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET ALL CUSTOMERS
exports.getCustomers = async (req, res) => {
  try {
    const { businessId } = req.user;
    const { search, page = 1, limit = 50 } = req.query;

    let query = `SELECT * FROM customers WHERE business_id = $1`;
    const params = [businessId];
    let paramCount = 2;

    if (search) {
      query += ` AND (first_name ILIKE $${paramCount} OR last_name ILIKE $${paramCount} OR phone ILIKE $${paramCount})`;
      params.push(`%${search}%`);
      paramCount++;
    }

    // Count
    const countResult = await pool.query(
      `SELECT COUNT(*) FROM (${query}) as sub`, params
    );
    const total = parseInt(countResult.rows[0].count);

    // Pagination
    const offset = (page - 1) * limit;
    query += ` ORDER BY created_at DESC LIMIT $${paramCount} OFFSET $${paramCount + 1}`;
    params.push(limit, offset);

    const result = await pool.query(query, params);

    res.json({
      success: true,
      total,
      page: parseInt(page),
      limit: parseInt(limit),
      totalPages: Math.ceil(total / limit),
      customers: result.rows
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// GET SINGLE CUSTOMER WITH HISTORY
exports.getCustomerById = async (req, res) => {
  try {
    const { id } = req.params;
    const { businessId } = req.user;

    const customer = await pool.query(
      'SELECT * FROM customers WHERE id = $1 AND business_id = $2',
      [id, businessId]
    );

    if (customer.rows.length === 0) {
      return res.status(404).json({ error: 'Customer not found' });
    }

    // Get purchase history
    const orders = await pool.query(
      `SELECT id, order_number, grand_total, payment_method, payment_status, created_at
       FROM orders
       WHERE customer_id = $1 AND business_id = $2
       ORDER BY created_at DESC LIMIT 50`,
      [id, businessId]
    );

    res.json({
      success: true,
      customer: customer.rows[0],
      purchaseHistory: orders.rows,
      totalOrders: orders.rows.length,
      totalSpent: orders.rows.reduce((sum, o) => sum + parseFloat(o.grand_total), 0)
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// UPDATE CUSTOMER
exports.updateCustomer = async (req, res) => {
  try {
    const { id } = req.params;
    const { businessId } = req.user;
    const { firstName, lastName, phone, email, address } = req.body;

    const result = await pool.query(
      `UPDATE customers SET first_name = $1, last_name = $2, phone = $3, email = $4, address = $5,
       updated_at = NOW() WHERE id = $6 AND business_id = $7 RETURNING *`,
      [firstName, lastName, phone, email, address, id, businessId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Customer not found' });
    }

    res.json({ success: true, message: 'Customer updated!', customer: result.rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ADD LOYALTY POINTS
exports.addLoyaltyPoints = async (req, res) => {
  try {
    const { id } = req.params;
    const { points } = req.body;
    const { businessId } = req.user;

    const result = await pool.query(
      `UPDATE customers SET loyalty_points = loyalty_points + $1, updated_at = NOW()
       WHERE id = $2 AND business_id = $3 RETURNING *`,
      [points, id, businessId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Customer not found' });
    }

    res.json({ success: true, message: `${points} points added!`, customer: result.rows[0] });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};