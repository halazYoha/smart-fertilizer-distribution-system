'use strict';

const Joi = require('joi');
const { ApiError } = require('./error.middleware');

/**
 * Returns an Express middleware that validates req.body against a Joi schema.
 * @param {Joi.ObjectSchema} schema
 */
const validate = (schema) => (req, res, next) => {
  const { error, value } = schema.validate(req.body, {
    abortEarly: false,       // collect all errors
    allowUnknown: false,     // reject unknown fields
    stripUnknown: true,      // strip unknown fields after validation
  });

  if (error) {
    const details = error.details.map((d) => ({
      field:   d.context?.key || d.path.join('.'),
      message: d.message.replace(/['"]/g, ''),
    }));
    return res.status(422).json({
      success: false,
      message: 'Validation failed.',
      errors:  details,
    });
  }

  req.body = value; // use the stripped & cast value
  next();
};

module.exports = { validate };
