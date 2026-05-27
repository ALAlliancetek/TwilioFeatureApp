// src/routes/user.routes.js
const express = require('express');
const { body, query } = require('express-validator');
const router = express.Router();

const { getProfile, updateProfile, searchUsers } = require('../controllers/userController');
const { protect } = require('../middleware/auth');
const { validate } = require('../middleware/validate');

// All user routes require authentication
router.use(protect);

// GET /users/profile
router.get('/profile', getProfile);

// PUT /users/profile
router.put(
  '/profile',
  [
    body('name').optional().trim().notEmpty().isLength({ max: 100 }),
    body('phone_number').optional({ nullable: true }).isMobilePhone(),
    body('avatar_url').optional({ nullable: true }).isURL(),
  ],
  validate,
  updateProfile
);

// GET /users/search?q=...&page=1&limit=20
router.get(
  '/search',
  [
    query('q').optional().trim(),
    query('page').optional().isInt({ min: 1 }),
    query('limit').optional().isInt({ min: 1, max: 100 }),
  ],
  validate,
  searchUsers
);

module.exports = router;

