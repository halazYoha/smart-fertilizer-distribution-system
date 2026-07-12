'use strict';

const express    = require('express');
const controller = require('./auth.controller');
const { protect } = require('../middleware/auth.middleware');
const { validate } = require('../middleware/validate.middleware');
const {
  loginSchema,
  refreshSchema,
  logoutSchema,
} = require('./auth.validation');

const router = express.Router();

// POST /api/v1/auth/login
router.post('/login',   validate(loginSchema),   controller.login);

// POST /api/v1/auth/logout
router.post('/logout',  validate(logoutSchema),  controller.logout);

// POST /api/v1/auth/refresh
router.post('/refresh', validate(refreshSchema), controller.refresh);

// GET  /api/v1/auth/me  — protected
router.get('/me', protect, controller.getMe);

module.exports = router;
