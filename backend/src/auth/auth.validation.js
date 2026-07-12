'use strict';

const Joi = require('joi');

/**
 * Validation schemas for auth endpoints using Joi.
 */

exports.loginSchema = Joi.object({
  username: Joi.string().trim().min(3).max(100).required().messages({
    'string.empty': 'Username is required.',
    'any.required': 'Username is required.',
  }),
  password: Joi.string().min(6).max(128).required().messages({
    'string.empty': 'Password is required.',
    'string.min':   'Password must be at least 6 characters.',
    'any.required': 'Password is required.',
  }),
});

exports.refreshSchema = Joi.object({
  refreshToken: Joi.string().required().messages({
    'string.empty': 'Refresh token is required.',
    'any.required': 'Refresh token is required.',
  }),
});

exports.logoutSchema = Joi.object({
  refreshToken: Joi.string().required().messages({
    'string.empty': 'Refresh token is required.',
    'any.required': 'Refresh token is required.',
  }),
});
