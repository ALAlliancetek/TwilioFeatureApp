// src/services/twilioService.js
const twilio = require('twilio');
const logger = require('../utils/logger');

const AccessToken = twilio.jwt.AccessToken;
const { VideoGrant, VoiceGrant } = AccessToken;

/**
 * Generate a Twilio Video access token for a participant joining a room.
 *
 * @param {string} identity - unique user identifier (userId or email)
 * @param {string} roomName - name of the video room
 * @returns {string} signed JWT token
 */
const generateVideoToken = (identity, roomName) => {
  const ttl = parseInt(process.env.TWILIO_VIDEO_TOKEN_TTL || '3600', 10);

  const token = new AccessToken(
    process.env.TWILIO_ACCOUNT_SID,
    process.env.TWILIO_API_KEY,
    process.env.TWILIO_API_SECRET,
    { identity, ttl }
  );

  const videoGrant = new VideoGrant({ room: roomName });
  token.addGrant(videoGrant);

  logger.debug(`[Twilio] Video token generated for identity=${identity} room=${roomName}`);
  return token.toJwt();
};

/**
 * Generate a Twilio Voice access token for making/receiving calls.
 *
 * @param {string} identity - unique user identifier
 * @returns {string} signed JWT token
 */
const generateVoiceToken = (identity) => {
  const ttl = parseInt(process.env.TWILIO_VOICE_TOKEN_TTL || '3600', 10);

  const token = new AccessToken(
    process.env.TWILIO_ACCOUNT_SID,
    process.env.TWILIO_API_KEY,
    process.env.TWILIO_API_SECRET,
    { identity, ttl }
  );

  const voiceGrant = new VoiceGrant({
    outgoingApplicationSid: process.env.TWILIO_TWIML_APP_SID,
    pushCredentialSid: process.env.TWILIO_PUSH_CREDENTIAL_SID,
    incomingAllow: true,
  });
  token.addGrant(voiceGrant);

  logger.debug(`[Twilio] Voice token generated for identity=${identity}`);
  return token.toJwt();
};

/**
 * Generate TwiML response for outgoing voice call.
 * Used by the TwiML App Voice URL on your server.
 *
 * @param {string} to - phone number or client identity
 * @returns {string} TwiML XML string
 */
const generateOutboundTwiML = (to) => {
  const VoiceResponse = twilio.twiml.VoiceResponse;
  const response = new VoiceResponse();
  const dial = response.dial({ callerId: process.env.TWILIO_CALLER_ID || '+15005550006' });

  // If 'to' starts with 'client:' it's an app identity, otherwise it's a phone number
  if (to && to.startsWith('client:')) {
    dial.client(to.replace('client:', ''));
  } else if (to) {
    dial.number(to);
  }

  return response.toString();
};

module.exports = { generateVideoToken, generateVoiceToken, generateOutboundTwiML };

