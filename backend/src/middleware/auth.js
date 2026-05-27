// src/middleware/auth.js
const { verifyAccessToken } = require('../services/tokenService');
const User = require('../models/User');
const { errorResponse } = require('../utils/apiResponse');
const logger = require('../utils/logger');

/**
 * Protect route — validates Bearer JWT and attaches req.user
 */
const protect = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return errorResponse(res, 'Access denied. No token provided.', 401);
    }

    const token = authHeader.split(' ')[1];
    const decoded = verifyAccessToken(token);

    const user = await User.findById(decoded.sub).select('-password -refresh_tokens');
    if (!user || !user.is_active) {
      return errorResponse(res, 'User not found or account disabled.', 401);
    }

    req.user = user;
    next();
  } catch (error) {
    logger.warn(`[Auth] Invalid token: ${error.message}`);
    if (error.name === 'TokenExpiredError') {
      return errorResponse(res, 'Token expired. Please refresh.', 401);
    }
    return errorResponse(res, 'Invalid token.', 401);
  }
};

module.exports = { protect };

