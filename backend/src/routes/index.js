const express = require('express');
const guestRoutes = require('./guestRoutes');
const roomRoutes = require('./roomRoutes');
const bookingRoutes = require('./bookingRoutes');

const router = express.Router();

// Sử dụng routes
router.use('/guests', guestRoutes);
router.use('/rooms', roomRoutes);
router.use('/bookings', bookingRoutes);

// Health check endpoint
router.get('/health', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Hotel Management API is running',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development'
  });
});

// API info endpoint
router.get('/', (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Welcome to Hotel Management API',
    version: '1.0.0',
    endpoints: {
      guests: '/api/guests',
      rooms: '/api/rooms',
      bookings: '/api/bookings',
      health: '/api/health'
    },
    documentation: 'API documentation will be available soon'
  });
});

module.exports = router;