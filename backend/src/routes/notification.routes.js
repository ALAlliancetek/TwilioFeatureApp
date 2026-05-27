// src/routes/notification.routes.js
const express = require('express');
const { body } = require('express-validator');
const router = express.Router();

const { registerToken, unregisterToken } = require('../controllers/notificationController');
const { protect } = require('../middleware/auth');
const { validate } = require('../middleware/validate');

router.use(protect);

// POST /notifications/register
router.post(
  '/register',
  [
    body('fcm_token').notEmpty().withMessage('fcm_token is required'),
    body('platform').optional().isIn(['android', 'ios', 'flutter']),
  ],
  validate,
  registerToken
);

// POST /notifications/unregister
router.post(
  '/unregister',
  [body('fcm_token').notEmpty().withMessage('fcm_token is required')],
  validate,
  unregisterToken
);

module.exports = router;

