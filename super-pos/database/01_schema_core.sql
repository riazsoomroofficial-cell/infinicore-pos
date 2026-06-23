-- ============================================
-- POS SALES MODULE - Complete Schema
-- ============================================

-- POS Sessions (Cashier shift tracking)
CREATE TABLE pos_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id),
    cashier_id UUID REFERENCES users(id),
    register_number VARCHAR(20),
    opening_balance DECIMAL(12,2) DEFAULT 0,
    closing_balance DECIMAL(12,2),
    total_sales DECIMAL(12,2) DEFAULT 0,
    total_cash DECIMAL(12,2) DEFAULT 0,
    total_card DECIMAL(12,2) DEFAULT 0,
    total_other DECIMAL(12,2) DEFAULT 0,
    opened_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP,
    status VARCHAR(20) DEFAULT 'open'
);

-- Orders Table (Sales)
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id),
    branch_id UUID,
    order_number VARCHAR(50) NOT NULL UNIQUE,
    invoice_number VARCHAR(50),
    
    -- References
    session_id UUID REFERENCES pos_sessions(id),
    cashier_id UUID REFERENCES users(id),
    customer_id UUID REFERENCES customers(id),
    
    -- Order Type
    order_type VARCHAR(20) DEFAULT 'sale', 
    -- sale, return, exchange, hold, park
    
    status VARCHAR(20) DEFAULT 'completed',
    -- pending, completed, cancelled, refunded, parked, held
    
    -- Amounts
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    discount_type VARCHAR(20), -- percentage, fixed
    discount_value DECIMAL(12,2) DEFAULT 0,
    discount_amount DECIMAL(12,2) DEFAULT 0,
    coupon_code VARCHAR(50),
    coupon_discount DECIMAL(12,2) DEFAULT 0,
    loyalty_points_used INTEGER DEFAULT 0,
    loyalty_discount DECIMAL(12,2) DEFAULT 0,
    tax_rate DECIMAL(5,2) DEFAULT 0,
    tax_amount DECIMAL(12,2) DEFAULT 0,
    service_charge DECIMAL(12,2) DEFAULT 0,
    rounding_adjustment DECIMAL(12,2) DEFAULT 0,
    grand_total DECIMAL(12,2) NOT NULL,
    
    -- Payment
    amount_paid DECIMAL(12,2) DEFAULT 0,
    balance_due DECIMAL(12,2) DEFAULT 0,
    change_amount DECIMAL(12,2) DEFAULT 0,
    payment_status VARCHAR(20) DEFAULT 'paid',
    
    -- Misc
    notes TEXT,
    kot_printed BOOLEAN DEFAULT false,
    receipt_printed BOOLEAN DEFAULT false,
    is_synced BOOLEAN DEFAULT true,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Order Items
CREATE TABLE order_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id),
    variant_id UUID,
    
    -- Product Info (snapshot at time of sale)
    product_name VARCHAR(255) NOT NULL,
    product_sku VARCHAR(100),
    barcode VARCHAR(100),
    
    -- Pricing
    quantity DECIMAL(10,3) NOT NULL DEFAULT 1,
    unit_price DECIMAL(12,2) NOT NULL,
    cost_price DECIMAL(12,2) DEFAULT 0,
    mrp DECIMAL(12,2),
    
    -- Discounts
    discount_type VARCHAR(20),
    discount_value DECIMAL(12,2) DEFAULT 0,
    discount_amount DECIMAL(12,2) DEFAULT 0,
    
    -- Totals
    tax_rate DECIMAL(5,2) DEFAULT 0,
    tax_amount DECIMAL(12,2) DEFAULT 0,
    total_price DECIMAL(12,2) NOT NULL,
    
    -- Status
    is_returned BOOLEAN DEFAULT false,
    return_quantity DECIMAL(10,3) DEFAULT 0,
    
    -- KOT
    kot_status VARCHAR(20) DEFAULT 'pending',
    kitchen_note TEXT,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Payments (Multiple payments per order)
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    business_id UUID REFERENCES businesses(id),
    
    payment_method VARCHAR(50) NOT NULL,
    -- cash, card, upi, wallet, gift_card, loyalty, credit, bank_transfer, cheque
    
    amount DECIMAL(12,2) NOT NULL,
    reference_number VARCHAR(100),
    card_last_four VARCHAR(4),
    bank_name VARCHAR(100),
    cheque_number VARCHAR(50),
    gift_card_number VARCHAR(50),
    
    transaction_fee DECIMAL(12,2) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'completed',
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Refunds/Returns
CREATE TABLE refunds (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    original_order_id UUID REFERENCES orders(id),
    business_id UUID REFERENCES businesses(id),
    refund_number VARCHAR(50) UNIQUE,
    
    refund_amount DECIMAL(12,2) NOT NULL,
    refund_method VARCHAR(50),
    reason TEXT,
    
    processed_by UUID REFERENCES users(id),
    approved_by UUID REFERENCES users(id),
    status VARCHAR(20) DEFAULT 'pending',
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Refund Items
CREATE TABLE refund_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    refund_id UUID REFERENCES refunds(id) ON DELETE CASCADE,
    order_item_id UUID REFERENCES order_items(id),
    quantity DECIMAL(10,3) NOT NULL,
    refund_amount DECIMAL(12,2) NOT NULL,
    reason VARCHAR(100)
);

-- Held/Parked Orders
CREATE TABLE parked_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id),
    cashier_id UUID REFERENCES users(id),
    park_label VARCHAR(50),
    order_data JSONB NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Coupons/Discounts
CREATE TABLE coupons (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id),
    
    code VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    
    discount_type VARCHAR(20) NOT NULL, -- percentage, fixed
    discount_value DECIMAL(12,2) NOT NULL,
    min_purchase_amount DECIMAL(12,2) DEFAULT 0,
    max_discount_amount DECIMAL(12,2),
    
    usage_limit INTEGER,
    used_count INTEGER DEFAULT 0,
    
    valid_from DATE,
    valid_to DATE,
    is_active BOOLEAN DEFAULT true,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Gift Cards
CREATE TABLE gift_cards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id UUID REFERENCES businesses(id),
    
    card_number VARCHAR(50) UNIQUE NOT NULL,
    pin VARCHAR(10),
    
    initial_balance DECIMAL(12,2) NOT NULL,
    current_balance DECIMAL(12,2) NOT NULL,
    
    purchased_by UUID REFERENCES customers(id),
    purchase_order_id UUID REFERENCES orders(id),
    
    expiry_date DATE,
    is_active BOOLEAN DEFAULT true,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Loyalty Points Transactions
CREATE TABLE loyalty_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    customer_id UUID REFERENCES customers(id),
    business_id UUID REFERENCES businesses(id),
    order_id UUID REFERENCES orders(id),
    
    points_earned INTEGER DEFAULT 0,
    points_redeemed INTEGER DEFAULT 0,
    points_balance INTEGER DEFAULT 0,
    
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- KOT (Kitchen Order Tickets) - For Restaurants
CREATE TABLE kitchen_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID REFERENCES orders(id),
    business_id UUID REFERENCES businesses(id),
    
    table_number VARCHAR(20),
    waiter_id UUID REFERENCES users(id),
    
    status VARCHAR(20) DEFAULT 'pending',
    -- pending, preparing, ready, served, cancelled
    
    priority VARCHAR(10) DEFAULT 'normal',
    -- low, normal, high, rush
    
    notes TEXT,
    printed_at TIMESTAMP,
    completed_at TIMESTAMP,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
)