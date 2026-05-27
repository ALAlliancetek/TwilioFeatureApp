// src/controllers/callController.js
const CallRecord = require('../models/CallRecord');
const { successResponse, errorResponse, paginatedResponse } = require('../utils/apiResponse');
const logger = require('../utils/logger');

// ─── GET /calls/history?page=1&limit=20&type=video ───────────────────────────
const getCallHistory = async (req, res, next) => {
  try {
    const { page = 1, limit = 20, type } = req.query;
    const skip = (parseInt(page, 10) - 1) * parseInt(limit, 10);
    const userId = req.user._id;

    const filter = {
      $or: [{ caller_id: userId }, { callee_id: userId }],
    };
    if (type && ['video', 'voice'].includes(type)) {
      filter.call_type = type;
    }

    const [calls, total] = await Promise.all([
      CallRecord.find(filter)
        .sort({ started_at: -1 })
        .skip(skip)
        .limit(parseInt(limit, 10)),
      CallRecord.countDocuments(filter),
    ]);

    return paginatedResponse(
      res,
      calls.map((c) => ({
        ...c.toPublicJSON(),
        call_direction: c.caller_id.toString() === userId.toString() ? 'outgoing' : 'incoming',
      })),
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

// ─── GET /calls/:id ──────────────────────────────────────────────────────────
const getCallDetails = async (req, res, next) => {
  try {
    const userId = req.user._id;
    const call = await CallRecord.findOne({
      _id: req.params.id,
      $or: [{ caller_id: userId }, { callee_id: userId }],
    });

    if (!call) return errorResponse(res, 'Call record not found.', 404);

    return successResponse(res, call.toPublicJSON());
  } catch (error) {
    next(error);
  }
};

// ─── POST /calls (internal — save call record) ───────────────────────────────
const saveCallRecord = async (req, res, next) => {
  try {
    const {
      callee_id,
      callee_name,
      call_type,
      status,
      duration_seconds,
      room_name,
    } = req.body;

    const record = await CallRecord.create({
      caller_id: req.user._id,
      caller_name: req.user.name,
      callee_id,
      callee_name,
      call_type,
      call_direction: 'outgoing',
      status: status || 'completed',
      duration_seconds,
      room_name,
      started_at: new Date(),
      ended_at: duration_seconds ? new Date(Date.now() - duration_seconds * 1000) : null,
    });

    logger.info(`[Calls] Record saved: ${record._id} type=${call_type}`);
    return successResponse(res, record.toPublicJSON(), 'Call record saved', 201);
  } catch (error) {
    next(error);
  }
};

module.exports = { getCallHistory, getCallDetails, saveCallRecord };

