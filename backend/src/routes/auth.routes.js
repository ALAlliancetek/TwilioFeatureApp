// src/routes/auth.routes.js
const express = require('express');
const { body } = require('express-validator');
const router = express.Router();

const { register, login, logout, refreshTokens, forgotPassword } = require('../controllers/authController');
const { protect } = require('../middleware/auth');
const { validate } = require('../middleware/validate');

// POST /auth/register
router.post(
  '/register',
  [
    body('email').isEmail().normalizeEmail().withMessage('Valid email required'),
    body('password').isLength({ min: 8 }).withMessage('Password must be at least 8 characters'),
    body('name').trim().notEmpty().withMessage('Name is required').isLength({ max: 100 }),
    body('phone_number').optional().isMobilePhone().withMessage('Invalid phone number'),
  ],
  validate,
  register
);

// POST /auth/login
router.post(
  '/login',
  [
    body('email').isEmail().normalizeEmail().withMessage('Valid email required'),
    body('password').notEmpty().withMessage('Password is required'),
  ],
  validate,
  login
);

// POST /auth/logout (protected)
router.post('/logout', protect, logout);

// POST /auth/refresh
router.post(
  '/refresh',
  [body('refresh_token').notEmpty().withMessage('refresh_token is required')],
  validate,
  refreshTokens
);

// POST /auth/forgot-password
router.post(
  '/forgot-password',
  [body('email').isEmail().normalizeEmail().withMessage('Valid email required')],
  validate,
  forgotPassword
);

module.exports = router;

