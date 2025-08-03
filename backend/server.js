const app = require('./src/app');
const { logger } = require('./src/utils/logger');

// Lấy port từ environment variables hoặc sử dụng default
const PORT = process.env.PORT || 5000;

// Khởi động server
const server = app.listen(PORT, () => {
  logger.success(`🚀 Server is running on port ${PORT}`);
  logger.info(`📱 Environment: ${process.env.NODE_ENV || 'development'}`);
  logger.info(`🌐 API URL: http://localhost:${PORT}/api`);
  logger.info(`💾 Database: ${process.env.MONGODB_URI ? 'MongoDB Connected' : 'MongoDB URI not configured'}`);
  
  if (process.env.NODE_ENV === 'development') {
    logger.info('📋 Available endpoints:');
    logger.info('   GET  /api              - API information');
    logger.info('   GET  /api/health       - Health check');
    logger.info('   GET  /api/guests       - Get all guests');
    logger.info('   POST /api/guests       - Create new guest');
    logger.info('   GET  /api/rooms        - Get all rooms');
    logger.info('   POST /api/rooms        - Create new room');
    logger.info('   GET  /api/bookings     - Get all bookings');
    logger.info('   POST /api/bookings     - Create new booking');
  }
});

// Handle server errors
server.on('error', (error) => {
  if (error.syscall !== 'listen') {
    throw error;
  }

  const bind = typeof PORT === 'string' ? 'Pipe ' + PORT : 'Port ' + PORT;

  switch (error.code) {
    case 'EACCES':
      logger.error(`${bind} requires elevated privileges`);
      process.exit(1);
      break;
    case 'EADDRINUSE':
      logger.error(`${bind} is already in use`);
      process.exit(1);
      break;
    default:
      throw error;
  }
});

// Graceful shutdown
const gracefulShutdown = (signal) => {
  logger.info(`\n${signal} received. Starting graceful shutdown...`);
  
  server.close((err) => {
    if (err) {
      logger.error('Error during server shutdown:', err);
      process.exit(1);
    }
    
    logger.info('✅ Server closed successfully');
    
    // Close database connection
    const mongoose = require('mongoose');
    mongoose.connection.close(() => {
      logger.info('✅ Database connection closed');
      logger.info('👋 Graceful shutdown completed');
      process.exit(0);
    });
  });
  
  // Force close after 10 seconds
  setTimeout(() => {
    logger.error('⚠️  Forced shutdown after 10 seconds');
    process.exit(1);
  }, 10000);
};

// Listen for shutdown signals
process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
process.on('SIGINT', () => gracefulShutdown('SIGINT'));

module.exports = server;