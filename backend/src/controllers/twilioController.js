// src/controllers/twilioController.js
const { generateVideoToken, generateVoiceToken, generateOutboundTwiML } = require('../services/twilioService');
const CallRecord = require('../models/CallRecord');
const { successResponse, errorResponse } = require('../utils/apiResponse');
const { v4: uuidv4 } = require('uuid');
const logger = require('../utils/logger');

// ─── POST /twilio/video-token ────────────────────────────────────────────────
const getVideoToken = async (req, res, next) => {
  try {
    const { room_name, identity } = req.body;

    // Use authenticated user's ID as identity if not provided
    const callIdentity = identity || req.user._id.toString();
    const roomName = room_name || `room_${uuidv4()}`;

    const token = generateVideoToken(callIdentity, roomName);

    logger.info(`[Twilio] Video token issued for user=${req.user._id} room=${roomName}`);

    return successResponse(res, {
      token,
      room_name: roomName,
      identity: callIdentity,
    });
  } catch (error) {
    next(error);
  }
};

// ─── POST /twilio/voice-token ────────────────────────────────────────────────
const getVoiceToken = async (req, res, next) => {
  try {
    const identity = req.user._id.toString();
    const token = generateVoiceToken(identity);

    logger.info(`[Twilio] Voice token issued for user=${identity}`);

    return successResponse(res, { token, identity });
  } catch (error) {
    next(error);
  }
};

// ─── POST /twilio/voice (TwiML App Voice URL) ───────────────────────────────
// This endpoint is called by Twilio — NOT the Flutter app directly.
// Configure this URL in your TwiML App in Twilio Console.
const voiceTwiML = (req, res) => {
  try {
    const to = req.body.To || req.body.to || '';
    logger.info(`[Twilio TwiML] Outbound call to: ${to}`);
    const twiml = generateOutboundTwiML(to);
    res.type('text/xml');
    res.send(twiml);
  } catch (error) {
    logger.error('[Twilio TwiML] Error generating TwiML:', error);
    res.status(500).send('<Response><Say>An error occurred</Say></Response>');
  }
};

// ─── POST /twilio/call-completed (Twilio Status Callback) ───────────────────
// Configure this as the Status Callback URL in your TwiML App.
const callStatusCallback = async (req, res, next) => {
  try {
    const {
      CallSid,
      CallStatus,
      CallDuration,
      To,
      From,
      Direction,
    } = req.body;

    logger.info(`[Twilio Callback] CallSid=${CallSid} status=${CallStatus} duration=${CallDuration}s`);

    // Map Twilio status to our enum
    const statusMap = {
      completed: 'completed',
      'no-answer': 'missed',
      busy: 'declined',
      failed: 'failed',
      canceled: 'declined',
    };

    // Respond to Twilio immediately
    res.status(200).send('OK');
  } catch (error) {
    next(error);
  }
};

module.exports = { getVideoToken, getVoiceToken, voiceTwiML, callStatusCallback };

