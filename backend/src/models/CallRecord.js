// src/models/CallRecord.js
const mongoose = require('mongoose');

const callRecordSchema = new mongoose.Schema(
  {
    caller_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    caller_name: { type: String, required: true },
    callee_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    callee_name: { type: String, required: true },
    call_type: {
      type: String,
      enum: ['video', 'voice'],
      required: true,
    },
    call_direction: {
      type: String,
      enum: ['outgoing', 'incoming'],
      required: true,
    },
    status: {
      type: String,
      enum: ['completed', 'missed', 'declined', 'failed'],
      default: 'failed',
    },
    duration_seconds: {
      type: Number,
      default: null,
    },
    room_name: { type: String, default: null }, // for video calls
    started_at: { type: Date, default: Date.now },
    ended_at: { type: Date, default: null },
  },
  {
    timestamps: { createdAt: 'created_at', updatedAt: 'updated_at' },
    toJSON: { virtuals: true },
  }
);

// ─── Indexes ───
callRecordSchema.index({ caller_id: 1, started_at: -1 });
callRecordSchema.index({ callee_id: 1, started_at: -1 });
callRecordSchema.index({ status: 1 });

// ─── toPublicJSON ───
callRecordSchema.methods.toPublicJSON = function () {
  return {
    id: this._id.toString(),
    caller_id: this.caller_id.toString(),
    caller_name: this.caller_name,
    callee_id: this.callee_id.toString(),
    callee_name: this.callee_name,
    call_type: this.call_type,
    call_direction: this.call_direction,
    status: this.status,
    duration_seconds: this.duration_seconds,
    started_at: this.started_at,
    ended_at: this.ended_at,
  };
};

module.exports = mongoose.model('CallRecord', callRecordSchema);

