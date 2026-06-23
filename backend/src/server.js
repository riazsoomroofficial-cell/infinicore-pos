require('dotenv').config();
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { pool } = require('./config/database');

// Route imports
const productRoutes = require('./routes/product.routes');
const orderRoutes = require('./routes/order.routes');
const customerRoutes = require('./routes/customer.routes');
const reportRoutes = require('./routes/report.routes');
const parkRoutes = require('./routes/park.routes');
const tableRoutes = require('./routes/table.routes');
const kotRoutes = require('./routes/kot.routes');
const printRoutes = require('./routes/print.routes');
const inventoryRoutes = require('./routes/inventory.routes');
const exportRoutes = require('./routes/export.routes');
const shiftRoutes = require('./routes/shift.routes');
const superAdminRoutes = require('./routes/superadmin.routes');
const branchRoutes = require('./routes/branch.routes');
const backupRoutes = require('./routes/backup.routes');
const menuRoutes = require('./routes/menu.routes');
const developerRoutes = require('./routes/developer.routes');
const userRoutes = require('./routes/user.routes');
const aboutRoutes = require('./routes/about.routes');

const app = express();

app.use(cors({
  origin: ['http://localhost:5173', 'http://localhost:5174'],
  credentials: true
}));
app.use(morgan('dev'));
app.use(express.json());

// ============ AUTH ROUTES ============

app.post('/api/auth/register', async (req, res) => {
  try {
    const { username, password, fullName, role, businessName } = req.body;
    const exist = await pool.query('SELECT id FROM users WHERE username = $1', [username]);
    if (exist.rows.length > 0) { return res.status(400).json({ error: 'Username already exists' }); }
    const biz = await pool.query('INSERT INTO businesses (name) VALUES ($1) RETURNING id', [businessName || 'My Store']);
    const businessId = biz.rows[0].id;
    const salt = await bcrypt.genSalt(10);
    const hash = await bcrypt.hash(password, salt);
    const user = await pool.query(`INSERT INTO users (business_id, username, password_hash, full_name, role) VALUES ($1, $2, $3, $4, $5) RETURNING id, username, full_name, role`, [businessId, username, hash, fullName, role || 'admin']);
    const token = jwt.sign({ userId: user.rows[0].id, businessId, role: user.rows[0].role }, process.env.JWT_SECRET, { expiresIn: '30d' });
    res.status(201).json({ success: true, token, user: user.rows[0] });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { username, password } = req.body;
    const result = await pool.query(`SELECT u.*, b.name as business_name, b.currency, b.tax_rate FROM users u LEFT JOIN businesses b ON u.business_id = b.id WHERE u.username = $1 AND u.is_active = true`, [username]);
    if (result.rows.length === 0) { return res.status(401).json({ error: 'Invalid credentials' }); }
    const user = result.rows[0];
    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) { return res.status(401).json({ error: 'Invalid credentials' }); }
    await pool.query('UPDATE users SET last_login = NOW() WHERE id = $1', [user.id]);
    const token = jwt.sign({ userId: user.id, businessId: user.business_id, role: user.role }, process.env.JWT_SECRET, { expiresIn: '30d' });
    res.json({ success: true, token, user: { id: user.id, username: user.username, fullName: user.full_name, role: user.role, businessId: user.business_id, businessName: user.business_name, currency: user.currency, taxRate: user.tax_rate } });
  } catch (err) { res.status(500).json({ error: err.message }); }
});

// ============ ALL ROUTES ============
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/customers', customerRoutes);
app.use('/api/reports', reportRoutes);
app.use('/api/park', parkRoutes);
app.use('/api/tables', tableRoutes);
app.use('/api/kot', kotRoutes);
app.use('/api/print', printRoutes);
app.use('/api/inventory', inventoryRoutes);
app.use('/api/export', exportRoutes);
app.use('/api/shift', shiftRoutes);
app.use('/api/super', superAdminRoutes);
app.use('/api/branches', branchRoutes);
app.use('/api/backup', backupRoutes);
app.use('/api/menu', menuRoutes);
app.use('/api/developer', developerRoutes);
app.use('/api/users', userRoutes);
app.use('/api/about', aboutRoutes);

app.get('/api/health', async (req, res) => {
  try { await pool.query('SELECT NOW()'); res.json({ status: 'OK', database: 'Connected' }); }
  catch (err) { res.status(500).json({ status: 'Error', database: err.message }); }
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => { console.log(`🚀 InfiniCore Server running on http://localhost:${PORT}`); });