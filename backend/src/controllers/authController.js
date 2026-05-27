// src/controllers/authController.js
const User = require('../models/User');
const {
  generateAccessToken,
  generateRefreshToken,
  verifyRefreshToken,
  expiryToSeconds,
} = require('../services/tokenService');
const { successResponse, errorResponse } = require('../utils/apiResponse');
const logger = require('../utils/logger');

// ─── POST /auth/register ────────────────────────────────────────────────────
const register = async (req, res, next) => {
  try {
    const { email, password, name, phone_number } = req.body;

    const existing = await User.findOne({ email: email.toLowerCase() });
    if (existing) {
      return errorResponse(res, 'An account with that email already exists.', 409);
    }

    const user = await User.create({ email, password, name, phone_number });

    const accessToken = generateAccessToken(user._id.toString());
    const refreshToken = generateRefreshToken(user._id.toString());

    // Store refresh token
    user.refresh_tokens.push({
      token: refreshToken,
      expires_at: new Date(Date.now() + expiryToSeconds(process.env.JWT_REFRESH_EXPIRY || '7d') * 1000),
    });
    await user.save({ validateBeforeSave: false });

    logger.info(`[Auth] New user registered: ${email}`);

    return successResponse(
      res,
      {
        access_token: accessToken,
        refresh_token: refreshToken,
        token_type: 'Bearer',
        expires_in: expiryToSeconds(process.env.JWT_ACCESS_EXPIRY || '1h'),
        user: user.toPublicJSON(),
      },
      'Registration successful',
      201
    );
  } catch (error) {
    next(error);
  }
};

// ─── POST /auth/login ────────────────────────────────────────────────────────
const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    const user = await User.findOne({ email: email.toLowerCase() }).select('+password');
    if (!user || !(await user.comparePassword(password))) {
      return errorResponse(res, 'Invalid email or password.', 401);
    }

    if (!user.is_active) {
      return errorResponse(res, 'Account has been disabled.', 403);
    }

    const accessToken = generateAccessToken(user._id.toString());
    const refreshToken = generateRefreshToken(user._id.toString());

    // Append new refresh token (keep last 5 devices)
    user.refresh_tokens.push({
      token: refreshToken,
      expires_at: new Date(Date.now() + expiryToSeconds(process.env.JWT_REFRESH_EXPIRY || '7d') * 1000),
    });
    if (user.refresh_tokens.length > 5) {
      user.refresh_tokens = user.refresh_tokens.slice(-5);
    }

    user.is_online = true;
    user.last_seen = new Date();
    await user.save({ validateBeforeSave: false });

    logger.info(`[Auth] User logged in: ${email}`);

    return successResponse(res, {
      access_token: accessToken,
      refresh_token: refreshToken,
      token_type: 'Bearer',
      expires_in: expiryToSeconds(process.env.JWT_ACCESS_EXPIRY || '1h'),
      user: user.toPublicJSON(),
    });
  } catch (error) {
    next(error);
  }
};

// ─── POST /auth/logout ───────────────────────────────────────────────────────
const logout = async (req, res, next) => {
  try {
    const user = req.user;
    const { refresh_token } = req.body;

    // Remove the provided refresh token
    if (refresh_token) {
      user.refresh_tokens = user.refresh_tokens.filter(
        (rt) => rt.token !== refresh_token
      );
    }

    user.is_online = false;
    user.last_seen = new Date();
    await user.save({ validateBeforeSave: false });

    logger.info(`[Auth] User logged out: ${user.email}`);
    return successResponse(res, null, 'Logged out successfully');
  } catch (error) {
    next(error);
  }
};

// ─── POST /auth/refresh ──────────────────────────────────────────────────────
const refreshTokens = async (req, res, next) => {
  try {
    const { refresh_token } = req.body;
    if (!refresh_token) {
      return errorResponse(res, 'Refresh token is required.', 400);
    }

    let decoded;
    try {
      decoded = verifyRefreshToken(refresh_token);
    } catch {
      return errorResponse(res, 'Invalid or expired refresh token.', 401);
    }

    const user = await User.findById(decoded.sub);
    if (!user) return errorResponse(res, 'User not found.', 401);

    const storedToken = user.refresh_tokens.find((rt) => rt.token === refresh_token);
    if (!storedToken) {
      return errorResponse(res, 'Refresh token not recognised. Please login again.', 401);
    }

    // Rotate tokens
    user.refresh_tokens = user.refresh_tokens.filter((rt) => rt.token !== refresh_token);
    const newAccessToken = generateAccessToken(user._id.toString());
    const newRefreshToken = generateRefreshToken(user._id.toString());
    user.refresh_tokens.push({
      token: newRefreshToken,
      expires_at: new Date(Date.now() + expiryToSeconds(process.env.JWT_REFRESH_EXPIRY || '7d') * 1000),
    });
    await user.save({ validateBeforeSave: false });

    return successResponse(res, {
      access_token: newAccessToken,
      refresh_token: newRefreshToken,
      token_type: 'Bearer',
      expires_in: expiryToSeconds(process.env.JWT_ACCESS_EXPIRY || '1h'),
      user: user.toPublicJSON(),
    });
  } catch (error) {
    next(error);
  }
};

// ─── POST /auth/forgot-password ─────────────────────────────────────────────
const forgotPassword = async (req, res, next) => {
  try {
    const { email } = req.body;
    // Always return success so we don't reveal whether email exists
    const user = await User.findOne({ email: email.toLowerCase() });
    if (user) {
      // TODO: send reset email with reset token
      logger.info(`[Auth] Password reset requested for: ${email}`);
    }
    return successResponse(
      res,
      null,
      'If that email exists, a reset link has been sent.'
    );
  } catch (error) {
    next(error);
  }
};

module.exports = { register, login, logout, refreshTokens, forgotPassword };

