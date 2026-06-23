const { pool } = require('../config/database');

// ============================================
// CREATE SALE / ORDER
// ============================================
exports.createOrder = async (req, res) => {
  const client = await pool.connect();
  
  try {
    await client.query('BEGIN');
    
    const { items, customerId, discountAmount, taxRate, paymentMethod, amountPaid, notes, orderType, branchId } = req.body;
    const { businessId, userId } = req.user;

    if (!items || items.length === 0) {
      return res.status(400).json({ error: 'Cart is empty' });
    }

    // Generate order number
    const now = new Date();
    const prefix = `INV-${now.getFullYear()}${String(now.getMonth()+1).padStart(2,'0')}${String(now.getDate()).padStart(2,'0')}`;
    const countResult = await client.query(
      `SELECT COUNT(*) as count FROM orders WHERE business_id = $1 AND DATE(created_at) = CURRENT_DATE`,
      [businessId]
    );
    const seq = String(parseInt(countResult.rows[0].count) + 1).padStart(4, '0');
    const orderNumber = `${prefix}-${seq}`;

    // Calculate totals
    let subtotal = 0;
    const orderItems = [];

    for (const item of items) {
      const product = await client.query(
        `SELECT * FROM products WHERE id = $1 AND business_id = $2 AND is_active = true`,
        [item.productId, businessId]
      );

      if (product.rows.length === 0) {
        throw new Error(`Product ${item.productId} not found`);
      }

      const prod = product.rows[0];

      if (prod.stock_quantity < item.quantity) {
        throw new Error(`Insufficient stock for ${prod.name}. Available: ${prod.stock_quantity}`);
      }

      const itemTotal = prod.selling_price * item.quantity;
      subtotal += itemTotal;

      orderItems.push({
        productId: prod.id,
        productName: prod.name,
        quantity: item.quantity,
        unitPrice: prod.selling_price,
        totalPrice: itemTotal
      });
    }

    const discount = discountAmount || 0;
    const taxPercent = taxRate || 0;
    const taxAmount = (subtotal - discount) * (taxPercent / 100);
    const grandTotal = subtotal - discount + taxAmount;
    const paid = amountPaid || grandTotal;
    const change = Math.max(0, paid - grandTotal);
    const paymentStatus = paid >= grandTotal ? 'paid' : 'partial';

    // Create order
    const order = await client.query(
      `INSERT INTO orders (
        business_id, order_number, cashier_id, customer_id,
        subtotal, discount_amount, tax_amount, grand_total,
        amount_paid, change_amount, payment_method, payment_status, notes, order_type, branch_id
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15)
      RETURNING *`,
      [
        businessId, orderNumber, userId, customerId || null,
        subtotal, discount, taxAmount, grandTotal,
        paid, change, paymentMethod || 'cash', paymentStatus, notes || null,
        orderType || 'dine-in', branchId || null
      ]
    );

    const orderId = order.rows[0].id;

    // Insert order items & update stock
    for (const item of orderItems) {
      await client.query(
        `INSERT INTO order_items (
          order_id, product_id, product_name, quantity, unit_price, total_price
        ) VALUES ($1, $2, $3, $4, $5, $6)`,
        [orderId, item.productId, item.productName, item.quantity, item.unitPrice, item.totalPrice]
      );

      await client.query(
        `UPDATE products SET stock_quantity = stock_quantity - $1, updated_at = NOW()
         WHERE id = $2`,
        [item.quantity, item.productId]
      );
    }

    // Record payment
    await client.query(
      `INSERT INTO payments (
        order_id, business_id, payment_method, amount
      ) VALUES ($1, $2, $3, $4)`,
      [orderId, businessId, paymentMethod || 'cash', paid]
    );

    // Update customer if exists
    if (customerId) {
      await client.query(
        `UPDATE customers SET total_purchases = total_purchases + $1, 
         loyalty_points = loyalty_points + FLOOR($1)
         WHERE id = $2`,
        [grandTotal, customerId]
      );
    }

    await client.query('COMMIT');

    // Get complete order with items
    const completeOrder = await client.query(
      `SELECT o.*, 
        json_agg(json_build_object(
          'id', oi.id, 'productName', oi.product_name,
          'quantity', oi.quantity, 'unitPrice', oi.unit_price,
          'totalPrice', oi.total_price
        )) as items
       FROM orders o
       LEFT JOIN order_items oi ON o.id = oi.order_id
       WHERE o.id = $1
       GROUP BY o.id`,
      [orderId]
    );

    res.status(201).json({
      success: true,
      message: 'Sale completed successfully',
      order: completeOrder.rows[0]
    });

  } catch (err) {
    await client.query('ROLLBACK');
    console.error('Order error:', err);
    res.status(400).json({ error: err.message });
  } finally {
    client.release();
  }
};

// ============================================
// GET ORDERS (Today's Sales)
// ============================================
exports.getOrders = async (req, res) => {
  try {
    const { businessId } = req.user;
    const { date, page = 1, limit = 50, orderType } = req.query;

    let query = `
      SELECT o.*, u.full_name as cashier_name,
        json_agg(json_build_object(
          'productName', oi.product_name,
          'quantity', oi.quantity,
          'unitPrice', oi.unit_price,
          'totalPrice', oi.total_price
        )) as items
      FROM orders o
      LEFT JOIN users u ON o.cashier_id = u.id
      LEFT JOIN order_items oi ON o.id = oi.order_id
      WHERE o.business_id = $1
    `;
    const params = [businessId];
    let paramCount = 2;

    if (date) {
      query += ` AND DATE(o.created_at) = $${paramCount}`;
      params.push(date);
      paramCount++;
    } else {
      query += ` AND DATE(o.created_at) = CURRENT_DATE`;
    }

    if (orderType) {
      query += ` AND o.order_type = $${paramCount}`;
      params.push(orderType);
      paramCount++;
    }

    query += ` GROUP BY o.id, u.full_name ORDER BY o.created_at DESC`;

    const countQuery = `SELECT COUNT(*) FROM (${query}) as sub`;
    const countResult = await pool.query(countQuery, params);
    const total = parseInt(countResult.rows[0].count);

    const offset = (page - 1) * limit;
    query += ` LIMIT $${paramCount} OFFSET $${paramCount + 1}`;
    params.push(limit, offset);

    const result = await pool.query(query, params);

    res.json({
      success: true,
      total,
      page: parseInt(page),
      limit: parseInt(limit),
      orders: result.rows
    });

  } catch (err) {
    console.error('Get orders error:', err);
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// GET SINGLE ORDER
// ============================================
exports.getOrderById = async (req, res) => {
  try {
    const { id } = req.params;
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT o.*, u.full_name as cashier_name,
        json_agg(json_build_object(
          'productName', oi.product_name,
          'quantity', oi.quantity,
          'unitPrice', oi.unit_price,
          'totalPrice', oi.total_price
        )) as items
       FROM orders o
       LEFT JOIN users u ON o.cashier_id = u.id
       LEFT JOIN order_items oi ON o.id = oi.order_id
       WHERE o.id = $1 AND o.business_id = $2
       GROUP BY o.id, u.full_name`,
      [id, businessId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Order not found' });
    }

    res.json({ success: true, order: result.rows[0] });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// GET TODAY'S SALES SUMMARY
// ============================================
exports.getTodaySummary = async (req, res) => {
  try {
    const { businessId } = req.user;

    const result = await pool.query(
      `SELECT 
        COUNT(*) as total_orders,
        COALESCE(SUM(grand_total), 0) as total_sales,
        COALESCE(SUM(discount_amount), 0) as total_discount,
        COALESCE(SUM(tax_amount), 0) as total_tax,
        COUNT(DISTINCT cashier_id) as active_cashiers,
        COUNT(DISTINCT customer_id) as customers_served
       FROM orders
       WHERE business_id = $1 AND DATE(created_at) = CURRENT_DATE`,
      [businessId]
    );

    const payments = await pool.query(
      `SELECT payment_method, COUNT(*) as count, SUM(amount) as total
       FROM payments
       WHERE business_id = $1 AND DATE(created_at) = CURRENT_DATE
       GROUP BY payment_method`,
      [businessId]
    );

    res.json({
      success: true,
      summary: result.rows[0],
      paymentBreakdown: payments.rows
    });

  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};