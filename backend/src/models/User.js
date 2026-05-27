// src/models/User.js
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    email: {
      type: String,
      required: [true, 'Email is required'],
      unique: true,
      lowercase: true,
      trim: true,
      match: [/^\S+@\S+\.\S+$/, 'Please provide a valid email'],
    },
    password: {
      type: String,
      required: [true, 'Password is required'],
      minlength: [8, 'Password must be at least 8 characters'],
      select: false, // never return password in queries
    },
    name: {
      type: String,
      required: [true, 'Name is required'],
      trim: true,
      maxlength: [100, 'Name cannot exceed 100 characters'],
    },
    phone_number: {
      type: String,
      trim: true,
      default: null,
    },
    avatar_url: {
      type: String,
      default: null,
    },
    is_online: {
      type: Boolean,
      default: false,
    },
    fcm_tokens: [
      {
        token: String,
        platform: { type: String, enum: ['android', 'ios', 'flutter'], default: 'flutter' },
        created_at: { type: Date, default: Date.now },
      },
    ],
    refresh_tokens: [
      {
        token: String,
        expires_at: Date,
        created_at: { type: Date, default: Date.now },
      },
    ],
    is_active: {
      type: Boolean,
      default: true,
    },
    last_seen: {
      type: Date,
      default: null,
    },
    password_reset_token: String,
    password_reset_expires: Date,
  },
  {
    timestamps: { createdAt: 'created_at', updatedAt: 'updated_at' },
    toJSON: { virtuals: true },
    toObject: { virtuals: true },
  }
);

// ─── Indexes ───
// NOTE: email index is already created by `unique: true` in the field definition above.
// Only add additional indexes here that are NOT already implicit from the schema.
userSchema.index({ name: 'text' });
userSchema.index({ is_online: 1 });

// ─── Pre-save: hash password ───
userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  const salt = await bcrypt.genSalt(12);
  this.password = await bcrypt.hash(this.password, salt);
  next();
});

// ─── Instance method: compare password ───
userSchema.methods.comparePassword = async function (candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

// ─── Instance method: toPublicJSON ───
userSchema.methods.toPublicJSON = function () {
  return {
    id: this._id.toString(),
    email: this.email,
    name: this.name,
    avatar_url: this.avatar_url,
    phone_number: this.phone_number,
    is_online: this.is_online,
    created_at: this.created_at,
  };
};

module.exports = mongoose.model('User', userSchema);

