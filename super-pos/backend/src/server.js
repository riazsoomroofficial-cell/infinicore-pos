require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');

// Database
const { pool } = require('./config/database');

// Routes
const authRoutes = require('./routes/auth.routes');
const posRoutes = require('./routes/pos.routes');

const app = express();

// Security
app.use(helmet());
app.use(cors());
app.use(morgan('dev'));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100,
  message: { error: 'Too many requests, please try again later.' }
});
app.use('/api/', limiter);

// Body parser
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Serve uploaded files
app.use('/uploads', express.static('uploads'));

// ============ API ROUTES ============

// Health check
app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'OK', 
    timestamp: new Date(),
    uptime: process.uptime()
  });
});

// Auth routes (Public)
app.use('/api/auth', authRoutes);

// POS routes (Protected)
app.use('/api/pos', posRoutes);

// 404 handler
app.use((req, res) => {
  res.status(404).json({ error: 'Route not found' });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error('❌ Error:', err.stack);
  res.status(err.status || 500).json({
    error: process.env.NODE_ENV === 'development' ? err.message : 'Internal server error'
  });
});

// Start server
const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`
╔══════════════════════════════════════╗
║   🚀 SUPER POS SERVER RUNNING       ║
║   📍 http://localhost:${PORT}          ║
║   🌍 Environment: ${process.env.NODE_ENV || 'development'}        ║
║   📊 API: http://localhost:${PORT}/api ║
╚══════════════════════════════════════╝
  `);
});

module.exports = app;