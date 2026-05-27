// src/routes/call.routes.js
const express = require('express');
const { query, body } = require('express-validator');
const router = express.Router();

const { getCallHistory, getCallDetails, saveCallRecord } = require('../controllers/callController');
const { protect } = require('../middleware/auth');
const { validate } = require('../middleware/validate');

router.use(protect);

// GET /calls/history?page=1&limit=20&type=video
router.get(
  '/history',
  [
    query('page').optional().isInt({ min: 1 }),
    query('limit').optional().isInt({ min: 1, max: 100 }),
    query('type').optional().isIn(['video', 'voice']),
  ],
  validate,
  getCallHistory
);

// GET /calls/:id
router.get('/:id', getCallDetails);

// POST /calls
router.post(
  '/',
  [
    body('callee_id').notEmpty().withMessage('callee_id is required'),
    body('callee_name').notEmpty().withMessage('callee_name is required'),
    body('call_type').isIn(['video', 'voice']).withMessage('call_type must be video or voice'),
    body('status').optional().isIn(['completed', 'missed', 'declined', 'failed']),
    body('duration_seconds').optional().isInt({ min: 0 }),
  ],
  validate,
  saveCallRecord
);

module.exports = router;

