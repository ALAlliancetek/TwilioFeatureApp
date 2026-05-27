// src/middleware/validate.js
const { validationResult } = require('express-validator');
const { errorResponse } = require('../utils/apiResponse');

/**
 * Run after express-validator rules — returns 400 if any rule failed
 */
const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    const formatted = errors.array().map((e) => ({
      field: e.path,
      message: e.msg,
    }));
    return errorResponse(res, 'Validation failed', 400, formatted);
  }
  next();
};

module.exports = { validate };

