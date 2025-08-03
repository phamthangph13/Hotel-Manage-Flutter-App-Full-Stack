const { authenticateToken, requireAdmin, generateToken, optionalAuth } = require('./auth');
const { errorHandler, notFound, asyncHandler } = require('./errorHandler');
const {
  validateGuest,
  validateRoom,
  validateBooking,
  validateObjectId,
  validatePagination,
  validateDateRange,
  handleValidationErrors
} = require('./validation');

module.exports = {
  // Auth middleware
  authenticateToken,
  requireAdmin,
  generateToken,
  optionalAuth,
  
  // Error handling middleware
  errorHandler,
  notFound,
  asyncHandler,
  
  // Validation middleware
  validateGuest,
  validateRoom,
  validateBooking,
  validateObjectId,
  validatePagination,
  validateDateRange,
  handleValidationErrors
};