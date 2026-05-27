// src/config/database.js
const mongoose = require('mongoose');
const logger = require('../utils/logger');

const connectDB = async () => {
  const uri = process.env.MONGODB_URI;

  if (!uri) {
    logger.error('MONGODB_URI is not set in environment variables. Check your backend/.env file.');
    process.exit(1);
  }

  // Mask password in logs for security
  const maskedUri = uri.replace(/:([^@]+)@/, ':****@');
  logger.info(`Connecting to MongoDB: ${maskedUri}`);

  try {
    const conn = await mongoose.connect(uri, {
      serverSelectionTimeoutMS: 15000,
      socketTimeoutMS: 45000,
      connectTimeoutMS: 15000,
    });
    logger.info(`✅ MongoDB connected: ${conn.connection.host}`);
  } catch (error) {
    logger.error(`MongoDB connection failed: ${error.message}`);

    // Provide specific guidance based on error type
    if (error.message.includes('ENOTFOUND') || error.message.includes('getaddrinfo')) {
      logger.error('→ DNS lookup failed. Check your cluster hostname in MONGODB_URI.');
    } else if (error.message.includes('Authentication failed') || error.message.includes('bad auth')) {
      logger.error('→ Authentication failed. Check your MongoDB username and password.');
      logger.error('→ If password has special chars (@, !, #, $), they must be URL-encoded.');
      logger.error('   Example: @ → %40,  ! → %21,  # → %23,  $ → %24');
    } else if (error.message.includes('IP') || error.message.includes('whitelist')) {
      logger.error('→ IP not whitelisted. In MongoDB Atlas → Network Access → Add 0.0.0.0/0');
    } else if (error.message.includes('MONGODB_URI')) {
      logger.error('→ MONGODB_URI is missing or malformed in your .env file.');
    }

    process.exit(1);
  }
};

mongoose.connection.on('disconnected', () => {
  logger.warn('MongoDB disconnected — attempting reconnect...');
});

mongoose.connection.on('reconnected', () => {
  logger.info('MongoDB reconnected');
});

mongoose.connection.on('error', (err) => {
  logger.error(`MongoDB runtime error: ${err.message}`);
});

module.exports = connectDB;
