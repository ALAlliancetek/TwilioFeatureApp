// src/controllers/userController.js
const User = require('../models/User');
const { successResponse, errorResponse, paginatedResponse } = require('../utils/apiResponse');
const logger = require('../utils/logger');

// ─── GET /users/profile ──────────────────────────────────────────────────────
const getProfile = async (req, res, next) => {
  try {
    return successResponse(res, req.user.toPublicJSON());
  } catch (error) {
    next(error);
  }
};

// ─── PUT /users/profile ──────────────────────────────────────────────────────
const updateProfile = async (req, res, next) => {
  try {
    const { name, phone_number, avatar_url } = req.body;
    const user = req.user;

    if (name) user.name = name;
    if (phone_number !== undefined) user.phone_number = phone_number;
    if (avatar_url !== undefined) user.avatar_url = avatar_url;

    await user.save({ validateBeforeSave: false });

    logger.info(`[User] Profile updated: ${user.email}`);
    return successResponse(res, user.toPublicJSON(), 'Profile updated');
  } catch (error) {
    next(error);
  }
};

// ─── GET /users/search?q=john&page=1&limit=20 ───────────────────────────────
const searchUsers = async (req, res, next) => {
  try {
    const { q, page = 1, limit = 20 } = req.query;
    const skip = (parseInt(page, 10) - 1) * parseInt(limit, 10);

    let filter = { is_active: true, _id: { $ne: req.user._id } };

    if (q && q.trim()) {
      filter.$or = [
        { name: { $regex: q.trim(), $options: 'i' } },
        { email: { $regex: q.trim(), $options: 'i' } },
      ];
    }

    const [users, total] = await Promise.all([
      User.find(filter)
        .select('name email avatar_url phone_number is_online')
        .sort({ name: 1 })
        .skip(skip)
        .limit(parseInt(limit, 10)),
      User.countDocuments(filter),
    ]);

    return paginatedResponse(
      res,
      users.map((u) => u.toPublicJSON()),
      {
        total,
        page: parseInt(page, 10),
        limit: parseInt(limit, 10),
        pages: Math.ceil(total / parseInt(limit, 10)),
      }
    );
  } catch (error) {
    next(error);
  }
};

module.exports = { getProfile, updateProfile, searchUsers };

