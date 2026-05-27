// src/routes/twilio.routes.js
const express = require('express');
const { body } = require('express-validator');
const router = express.Router();

const {
  getVideoToken,
  getVoiceToken,
  voiceTwiML,
  callStatusCallback,
} = require('../controllers/twilioController');
const { protect } = require('../middleware/auth');
const { validate } = require('../middleware/validate');

// POST /twilio/video-token (protected)
router.post(
  '/video-token',
  protect,
  [
    body('room_name').optional().trim().notEmpty().withMessage('room_name cannot be empty'),
    body('identity').optional().trim().notEmpty(),
  ],
  validate,
  getVideoToken
);

// POST /twilio/voice-token (protected)
router.post('/voice-token', protect, getVoiceToken);

// POST /twilio/voice — TwiML App Voice URL (called by Twilio, NOT the app)
// Twilio sends application/x-www-form-urlencoded
router.post('/voice', voiceTwiML);

// POST /twilio/status-callback — Twilio call status webhook
router.post('/status-callback', callStatusCallback);

module.exports = router;

