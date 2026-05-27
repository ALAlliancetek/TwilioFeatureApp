// src/controllers/notificationController.js
const User = require('../models/User');
const { successResponse, errorResponse } = require('../utils/apiResponse');
const logger = require('../utils/logger');

// ─── POST /notifications/register ───────────────────────────────────────────
const registerToken = async (req, res, next) => {
  try {
    const { fcm_token, platform = 'flutter' } = req.body;
    if (!fcm_token) return errorResponse(res, 'fcm_token is required', 400);

    const user = req.user;

    // Remove existing token if already registered (avoid duplicates)
    user.fcm_tokens = user.fcm_tokens.filter((t) => t.token !== fcm_token);

    // Add new entry
    user.fcm_tokens.push({ token: fcm_token, platform });

    // Keep only last 5 device tokens per user
    if (user.fcm_tokens.length > 5) {
      user.fcm_tokens = user.fcm_tokens.slice(-5);
    }

    await user.save({ validateBeforeSave: false });

    logger.info(`[Notifications] FCM token registered for user: ${user._id}`);
    return successResponse(res, null, 'FCM token registered');
  } catch (error) {
    next(error);
  }
};

// ─── POST /notifications/unregister ─────────────────────────────────────────
const unregisterToken = async (req, res, next) => {
  try {
    const { fcm_token } = req.body;
    const user = req.user;

    user.fcm_tokens = user.fcm_tokens.filter((t) => t.token !== fcm_token);
    await user.save({ validateBeforeSave: false });

    logger.info(`[Notifications] FCM token unregistered for user: ${user._id}`);
    return successResponse(res, null, 'FCM token unregistered');
  } catch (error) {
    next(error);
  }
};

module.exports = { registerToken, unregisterToken };

