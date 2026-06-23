const { Pool } = require('pg');
const pool = require('../config/database');
const { v4: uuidv4 } = require('uuid');

// ============================================
// POS SESSION MANAGEMENT
// ============================================

exports.openSession = async (req, res) => {
  try {
    const { registerNumber, openingBalance } = req.body;
    const { businessId, userId } = req.user;

    // Check if already open session
    const existing = await pool.query(
      `SELECT id FROM pos_sessions 
       WHERE cashier_id = $1 AND status = 'open'`,
      [userId]
    );

    if (existing.rows.length > 0) {
      return res.status(400).json({ 
        error: 'You already have an open session' 
      });
    }

    const session = await pool.query(
      `INSERT INTO pos_sessions 
       (business_id, cashier_id, register_number, opening_balance)
       VALUES ($1, $2, $3, $4) RETURNING *`,
      [businessId, userId, registerNumber, openingBalance]
    );

    res.json({
      success: true,
      session: session.rows[0]
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.closeSession = async (req, res) => {
  try {
    const { sessionId } = req.params;
    const { closingBalance } = req.body;

    const result = await pool.query(
      `UPDATE pos_sessions 
       SET closing_balance = $1, 
           closed_at = CURRENT_TIMESTAMP,
           status = 'closed'
       WHERE id = $2 AND status = 'open'
       RETURNING *`,
      [closingBalance, sessionId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Session not found' });
    }

    res.json({
      success: true,
      session: result.rows[0]
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// FAST BILLING / QUICK SALE
// ============================================

exports.quickSearch = async (req, res) => {
  try {
    const { query } = req.query;
    const { businessId } = req.user;

    const products = await pool.query(
      `SELECT id, name, sku, barcode, selling_price, 
              stock_quantity, image_url, category_id,
              tax_rate
       FROM products 
       WHERE business_id = $1 
         AND is_active = true
         AND (name ILIKE $2 
              OR sku ILIKE $2 
              OR barcode ILIKE $2)
       LIMIT 20`,
      [businessId, `%${query}%`]
    );

    res.json({
      success: true,
      count: products.rows.length,
      products: products.rows
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.getByBarcode = async (req, res) => {
  try {
    const { barcode } = req.params;
    const { businessId } = req.user;

    const product = await pool.query(
      `SELECT * FROM products 
       WHERE business_id = $1 
         AND barcode = $2 
         AND is_active = true`,
      [businessId, barcode]
    );

    if (product.rows.length === 0) {
      return res.status(404).json({ error: 'Product not found' });
    }

    res.json({
      success: true,
      product: product.rows[0]
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// CREATE SALE (FULL TRANSACTION)
// ============================================

exports.createSale = async (req, res) => {
  const client = await pool.connect();
  
  try {
    await client.query('BEGIN');
    
    const {
      items,
      customerId,
      discountType,
      discountValue,
      couponCode,
      loyaltyPointsRedeem,
      payments,
      notes,
      kotRequired,
      tableNumber
    } = req.body;
    
    const { businessId, userId } = req.user;
    
    // Generate order number
    const orderNumber = await generateOrderNumber(client, businessId);
    
    // Calculate totals
    let subtotal = 0;
    let totalTax = 0;
    let totalDiscount = 0;
    
    // Validate stock & calculate
    for (const item of items) {
      const product = await client.query(
        `SELECT * FROM products WHERE id = $1 AND business_id = $2`,
        [item.productId, businessId]
      );
      
      if (product.rows.length === 0) {
        throw new Error(`Product ${item.productId} not found`);
      }
      
      const prod = product.rows[0];
      
      // Check stock
      if (prod.stock_quantity < item.quantity) {
        throw new Error(`Insufficient stock for ${prod.name}`);
      }
      
      const itemTotal = prod.selling_price * item.quantity;
      const itemTax = itemTotal * (prod.tax_rate / 100);
      const itemDiscount = item.discountAmount || 0;
      
      subtotal += itemTotal;
      totalTax += itemTax;
      totalDiscount += itemDiscount;
    }
    
    // Apply coupon
    let couponDiscount = 0;
    if (couponCode) {
      const coupon = await validateCoupon(client, couponCode, businessId, subtotal);
      couponDiscount = coupon.discountAmount;
      totalDiscount += couponDiscount;
    }
    
    // Apply loyalty points
    let loyaltyDiscount = 0;
    if (loyaltyPointsRedeem) {
      loyaltyDiscount = loyaltyPointsRedeem * 0.01; // 1 point = 0.01
      totalDiscount += loyaltyDiscount;
    }
    
    // Calculate grand total
    const grandTotal = subtotal + totalTax - totalDiscount;
    const roundingAdjustment = Math.round(grandTotal) - grandTotal;
    const finalTotal = grandTotal + roundingAdjustment;
    
    // Create order
    const order = await client.query(
      `INSERT INTO orders (
        business_id, order_number, session_id, cashier_id,
        customer_id, subtotal, discount_type, discount_value,
        discount_amount, coupon_code, coupon_discount,
        loyalty_points_used, loyalty_discount,
        tax_amount, rounding_adjustment, grand_total,
        amount_paid, balance_due, change_amount,
        payment_status, notes, kot_printed
      ) VALUES (
        $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11,
        $12, $13, $14, $15, $16, $17, $18, $19, $20, $21, $22
      ) RETURNING *`,
      [
        businessId, orderNumber, req.body.sessionId, userId,
        customerId, subtotal, discountType, discountValue,
        totalDiscount, couponCode, couponDiscount,
        loyaltyPointsRedeem, loyaltyDiscount,
        totalTax, roundingAdjustment, finalTotal,
        calculateTotalPaid(payments), 
        finalTotal - calculateTotalPaid(payments),
        Math.max(0, calculateTotalPaid(payments) - finalTotal),
        calculateTotalPaid(payments) >= finalTotal ? 'paid' : 'partial',
        notes, kotRequired || false
      ]
    );
    
    const orderId = order.rows[0].id;
    
    // Insert order items & update stock
    for (const item of items) {
      const product = await client.query(
        `SELECT * FROM products WHERE id = $1`,
        [item.productId]
      );
      const prod = product.rows[0];
      const itemTotal = prod.selling_price * item.quantity;
      const itemTax = itemTotal * (prod.tax_rate / 100);
      
      await client.query(
        `INSERT INTO order_items (
          order_id, product_id, product_name, product_sku,
          barcode, quantity, unit_price, cost_price,
          tax_rate, tax_amount, total_price, kot_status
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)`,
        [
          orderId, prod.id, prod.name, prod.sku,
          prod.barcode, item.quantity, prod.selling_price,
          prod.cost_price, prod.tax_rate, itemTax,
          itemTotal - (item.discountAmount || 0),
          kotRequired ? 'pending' : 'not_applicable'
        ]
      );
      
      // Update stock
      await client.query(
        `UPDATE products SET stock_quantity = stock_quantity - $1,
         updated_at = CURRENT_TIMESTAMP WHERE id = $2`,
        [item.quantity, prod.id]
      );
      
      // Record inventory transaction
      await client.query(
        `INSERT INTO inventory_transactions (
          business_id, product_id, type, quantity, reference_id, created_by
        ) VALUES ($1, $2, 'sale', $3, $4, $5)`,
        [businessId, prod.id, -item.quantity, orderId, userId]
      );
    }
    
    // Insert payments
    for (const payment of payments) {
      await client.query(
        `INSERT INTO payments (
          order_id, business_id, payment_method, amount,
          reference_number, card_last_four, gift_card_number
        ) VALUES ($1, $2, $3, $4, $5, $6, $7)`,
        [
          orderId, businessId, payment.method, payment.amount,
          payment.reference, payment.cardLastFour, payment.giftCardNumber
        ]
      );
    }
    
    // Award loyalty points
    if (customerId) {
      const pointsEarned = Math.floor(finalTotal); // 1 point per dollar
      await client.query(
        `UPDATE customers SET loyalty_points = loyalty_points + $1,
         total_purchases = total_purchases + $2
         WHERE id = $3`,
        [pointsEarned, finalTotal, customerId]
      );
      
      await client.query(
        `INSERT INTO loyalty_transactions (
          customer_id, business_id, order_id,
          points_earned, points_balance, description
        ) VALUES ($1, $2, $3, $4, 
          (SELECT loyalty_points FROM customers WHERE id = $1), 'Purchase earned')`,
        [customerId, businessId, orderId, pointsEarned]
      );
    }
    
    await client.query('COMMIT');
    
    res.json({
      success: true,
      order: order.rows[0],
      orderNumber,
      message: 'Sale completed successfully'
    });
    
  } catch (err) {
    await client.query('ROLLBACK');
    res.status(400).json({ 
      success: false,
      error: err.message 
    });
  } finally {
    client.release();
  }
};

// ============================================
// HOLD / PARK ORDER
// ============================================

exports.holdOrder = async (req, res) => {
  try {
    const { parkLabel, orderData } = req.body;
    const { businessId, userId } = req.user;

    const parked = await pool.query(
      `INSERT INTO parked_orders (business_id, cashier_id, park_label, order_data)
       VALUES ($1, $2, $3, $4) RETURNING *`,
      [businessId, userId, parkLabel, JSON.stringify(orderData)]
    );

    res.json({
      success: true,
      parked: parked.rows[0]
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.getParkedOrders = async (req, res) => {
  try {
    const { businessId } = req.user;

    const parked = await pool.query(
      `SELECT * FROM parked_orders 
       WHERE business_id = $1 
       ORDER BY created_at DESC LIMIT 20`,
      [businessId]
    );

    res.json({
      success: true,
      orders: parked.rows
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

exports.resumeParkedOrder = async (req, res) => {
  try {
    const { parkId } = req.params;
    const { businessId } = req.user;

    const parked = await pool.query(
      `SELECT * FROM parked_orders WHERE id = $1 AND business_id = $2`,
      [parkId, businessId]
    );

    if (parked.rows.length === 0) {
      return res.status(404).json({ error: 'Parked order not found' });
    }

    // Delete from parked
    await pool.query('DELETE FROM parked_orders WHERE id = $1', [parkId]);

    res.json({
      success: true,
      order: parked.rows[0].order_data
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

// ============================================
// RETURNS / EXCHANGE
// ============================================

exports.processReturn = async (req, res) => {
  const client = await pool.connect();
  
  try {
    await client.query('BEGIN');
    
    const { originalOrderId, items, reason, refundMethod } = req.body;
    const { businessId, userId } = req.user;

    // Find original order
    const originalOrder = await client.query(
      `SELECT * FROM orders WHERE id = $1 AND business_id = $2`,
      [originalOrderId, businessId]
    );

    if (originalOrder.rows.length === 0) {
      throw new Error('Original order not found');
    }

    let totalRefund = 0;

    // Process each return item
    for (const item of items) {
      const orderItem = await client.query(
        `SELECT * FROM order_items WHERE id = $1 AND order_id = $2`,
        [item.orderItemId, originalOrderId]
      );

      if (orderItem.rows.length === 0) {
        throw new Error('Order item not found');
      }

      const returnQty = item.quantity;
      const refundAmount = orderItem.rows[0].unit_price * returnQty;
      totalRefund += refundAmount;

      // Update order item
      await client.query(
        `UPDATE order_items 
         SET is_returned = true, 
             return_quantity = return_quantity + $1 
         WHERE id = $2`,
        [returnQty, item.orderItemId]
      );

      // Restore stock
      await client.query(
        `UPDATE products SET stock_quantity = stock_quantity + $1 
         WHERE id = $2`,
        [returnQty, orderItem.rows[0].product_id]
      );
    }

    // Generate refund number
    const refundNumber = `REF-${Date.now()}-${Math.floor(Math.random() * 1000)}`;

    // Create refund record
    const refund = await client.query(
      `INSERT INTO refunds (
        original_order_id, business_id, refund_number,
        refund_amount, refund_method, reason, processed_by
      ) VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING *`,
      [originalOrderId, businessId, refundNumber, totalRefund, refundMethod, reason, userId]
    );

    await client.query('COMMIT');

    res.json({
      success: true,
      refund: refund.rows[0],
      refundNumber,
      refundAmount: totalRefund
    });

  } catch (err) {
    await client.query('ROLLBACK');
    res.status(400).json({ error: err.message });
  } finally {
    client.release();
  }
};

// ============================================
// HELPER FUNCTIONS
// ============================================

async function generateOrderNumber(client, businessId) {
  const date = new Date();
  const prefix = `ORD-${date.getFullYear()}${String(date.getMonth()+1).padStart(2,'0')}${String(date.getDate()).padStart(2,'0')}`;
  
  const count = await client.query(
    `SELECT COUNT(*) as count FROM orders 
     WHERE business_id = $1 AND DATE(created_at) = CURRENT_DATE`,
    [businessId]
  );
  
  const seq = String(parseInt(count.rows[0].count) + 1).padStart(4, '0');
  return `${prefix}-${seq}`;
}

async function validateCoupon(client, code, businessId, orderAmount) {
  const coupon = await client.query(
    `SELECT * FROM coupons 
     WHERE code = $1 AND business_id = $2 
       AND is_active = true 
       AND (valid_from IS NULL OR valid_from <= CURRENT_DATE)
       AND (valid_to IS NULL OR valid_to >= CURRENT_DATE)
       AND (usage_limit IS NULL OR used_count < usage_limit)`,
    [code, businessId]
  );

  if (coupon.rows.length === 0) {
    throw new Error('Invalid or expired coupon');
  }

  const c = coupon.rows[0];

  if (orderAmount < c.min_purchase_amount) {
    throw new Error(`Minimum purchase of ${c.min_purchase_amount} required`);
  }

  let discountAmount = 0;
  if (c.discount_type === 'percentage') {
    discountAmount = orderAmount * (c.discount_value / 100);
    if (c.max_discount_amount) {
      discountAmount = Math.min(discountAmount, c.max_discount_amount);
    }
  } else {
    discountAmount = c.discount_value;
  }

  // Update usage count
  await client.query(
    'UPDATE coupons SET used_count = used_count + 1 WHERE id = $1',
    [c.id]
  );

  return { ...c, discountAmount };
}

function calculateTotalPaid(payments) {
  return payments.reduce((sum, p) => sum + parseFloat(p.amount || 0), 0);
}

module.exports = exports;