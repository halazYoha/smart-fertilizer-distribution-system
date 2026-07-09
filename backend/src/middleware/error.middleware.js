'use strict';

const logger = require('../utils/logger');

/**
 * Global error handler middleware.
 * Must be registered AFTER all routes.
 */
const errorHandler = (err, req, res, next) => { // eslint-disable-line no-unused-vars
  let statusCode = err.statusCode || 500;
  let message    = err.message    || 'Internal Server Error';

  // Knex / PostgreSQL specific errors
  if (err.code === '23505') { // unique_violation
    statusCode = 409;
    message = 'A record with this information already exists.';
  } else if (err.code === '23503') { // foreign_key_violation
    statusCode = 400;
    message = 'Referenced record does not exist.';
  } else if (err.code === '22P02') { // invalid_text_representation (bad UUID etc.)
    statusCode = 400;
    message = 'Invalid data format provided.';
  }

  // JWT errors
  if (err.name === 'JsonWebTokenError')  { statusCode = 401; message = 'Invalid token.'; }
  if (err.name === 'TokenExpiredError')  { statusCode = 401; message = 'Token has expired.'; }

  logger.error(`[${statusCode}] ${message}`, {
    url:    req.originalUrl,
    method: req.method,
    stack:  process.env.NODE_ENV === 'development' ? err.stack : undefined,
  });

  res.status(statusCode).json({
    success: false,
    message,
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
  });
};

/**
 * 404 handler for unmatched routes.
 */
const notFound = (req, res) => {
  res.status(404).json({
    success: false,
    message: `Route ${req.method} ${req.originalUrl} not found.`,
  });
};

/**
 * Create a custom API error with an HTTP status code.
 */
class ApiError extends Error {
  constructor(message, statusCode = 500) {
    super(message);
    this.statusCode = statusCode;
    this.name = 'ApiError';
    Error.captureStackTrace(this, this.constructor);
  }
}

module.exports = { errorHandler, notFound, ApiError };
