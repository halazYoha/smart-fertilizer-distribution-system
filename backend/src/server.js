'use strict';

require('dotenv').config();
require('express-async-errors');

const express    = require('express');
const helmet     = require('helmet');
const cors       = require('cors');
const morgan     = require('morgan');
const compression = require('compression');
const rateLimit  = require('express-rate-limit');

const logger     = require('./utils/logger');
const { errorHandler, notFound } = require('./middleware/error.middleware');
const db         = require('./config/db');

// ── Route imports ─────────────────────────────────────────────
const authRoutes         = require('./routes/auth.routes');
const farmerRoutes       = require('./routes/farmer.routes');
const seasonRoutes       = require('./routes/season.routes');
const estimationRoutes   = require('./routes/estimation.routes');
const paymentRoutes      = require('./routes/payment.routes');
const allocationRoutes   = require('./routes/allocation.routes');
const warehouseRoutes    = require('./routes/warehouse.routes');
const collectionRoutes   = require('./routes/collection.routes');
const notificationRoutes = require('./routes/notification.routes');
const reportRoutes       = require('./routes/report.routes');
const userRoutes         = require('./routes/user.routes');

const app = express();

// ── Security & Compression ────────────────────────────────────
app.use(helmet());
app.use(compression());

// ── CORS ──────────────────────────────────────────────────────
app.use(cors({
  origin: process.env.ALLOWED_ORIGINS?.split(',') || '*',
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

// ── Rate Limiting ─────────────────────────────────────────────
const limiter = rateLimit({
  windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS) || 15 * 60 * 1000,
  max:      parseInt(process.env.RATE_LIMIT_MAX)        || 100,
  message:  { success: false, message: 'Too many requests, please try again later.' },
  standardHeaders: true,
  legacyHeaders:   false,
});
app.use('/api/', limiter);

// ── Body Parsing ──────────────────────────────────────────────
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// ── HTTP Logging ──────────────────────────────────────────────
if (process.env.NODE_ENV !== 'test') {
  app.use(morgan('combined', {
    stream: { write: (message) => logger.http(message.trim()) },
  }));
}

// ── Health Check ──────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({
    success: true,
    message: 'SFDS API is running',
    environment: process.env.NODE_ENV,
    timestamp: new Date().toISOString(),
  });
});

// ── API Routes ────────────────────────────────────────────────
const API = '/api/v1';
app.use(`${API}/auth`,          authRoutes);
app.use(`${API}/farmers`,       farmerRoutes);
app.use(`${API}/seasons`,       seasonRoutes);
app.use(`${API}/estimations`,   estimationRoutes);
app.use(`${API}/payments`,      paymentRoutes);
app.use(`${API}/allocations`,   allocationRoutes);
app.use(`${API}/warehouses`,    warehouseRoutes);
app.use(`${API}/collections`,   collectionRoutes);
app.use(`${API}/notifications`, notificationRoutes);
app.use(`${API}/reports`,       reportRoutes);
app.use(`${API}/users`,         userRoutes);

// ── 404 & Error Handlers ──────────────────────────────────────
app.use(notFound);
app.use(errorHandler);

// ── Start Server ──────────────────────────────────────────────
const PORT = process.env.PORT || 5000;

const startServer = async () => {
  try {
    await db.raw('SELECT 1');
    logger.info('✅ PostgreSQL connected successfully');

    app.listen(PORT, () => {
      logger.info(`🚀 SFDS API running on port ${PORT} [${process.env.NODE_ENV}]`);
    });
  } catch (error) {
    logger.error('❌ Failed to connect to database:', error.message);
    process.exit(1);
  }
};

startServer();

module.exports = app; // for testing
