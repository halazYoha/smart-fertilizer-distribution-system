'use strict';

const jwt    = require('jsonwebtoken');
const db     = require('../config/db');
const logger = require('../utils/logger');
const { ApiError } = require('./error.middleware');
const { ROLES }    = require('../config/constants');

/**
 * Protect route — verifies JWT Bearer token.
 */
exports.protect = async (req, res, next) => {
  const authHeader = req.headers.authorization;
  if (!authHeader?.startsWith('Bearer ')) {
    return next(new ApiError('No authentication token provided.', 401));
  }

  const token = authHeader.split(' ')[1];
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    const user = await db('users as u')
      .join('roles as r', 'u.role_id', 'r.id')
      .where({ 'u.id': decoded.id, 'u.is_active': true })
      .select('u.id', 'u.first_name', 'u.last_name', 'r.name as role')
      .first();

    if (!user) return next(new ApiError('User no longer exists or is inactive.', 401));

    req.user = user;
    next();
  } catch (err) {
    next(err); // JsonWebTokenError / TokenExpiredError handled globally
  }
};

/**
 * Restrict access to specified roles.
 * Usage: authorize(ROLES.ADMIN, ROLES.CASHIER)
 */
exports.authorize = (...allowedRoles) => (req, res, next) => {
  if (!allowedRoles.includes(req.user?.role)) {
    logger.warn(`Unauthorized access attempt by user ${req.user?.id} (role: ${req.user?.role})`);
    return next(new ApiError('You do not have permission to perform this action.', 403));
  }
  next();
};

// Role shorthand helpers
exports.onlyAdmin       = exports.authorize(ROLES.ADMIN);
exports.onlyOfficer     = exports.authorize(ROLES.AGRICULTURAL_OFFICER, ROLES.ADMIN);
exports.onlyCashier     = exports.authorize(ROLES.CASHIER, ROLES.ADMIN);
exports.onlyWarehouse   = exports.authorize(ROLES.WAREHOUSE_OFFICER, ROLES.ADMIN);
exports.onlyFarmer      = exports.authorize(ROLES.FARMER);
exports.officeStaff     = exports.authorize(
  ROLES.ADMIN, ROLES.AGRICULTURAL_OFFICER, ROLES.CASHIER, ROLES.WAREHOUSE_OFFICER
);
