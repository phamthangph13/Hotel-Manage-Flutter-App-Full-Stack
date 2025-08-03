const { BookingService } = require('../services');
const { logger } = require('../utils/logger');

class BookingController {
  async createBooking(req, res) {
    try {
      const booking = await BookingService.createBooking(req.body);
      res.status(201).json({
        success: true,
        message: 'Booking created successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in createBooking controller:', error.message);
      res.status(400).json({
        success: false,
        message: error.message
      });
    }
  }

  async getAllBookings(req, res) {
    try {
      const options = {
        page: req.query.page,
        limit: req.query.limit,
        sortBy: req.query.sortBy,
        sortOrder: req.query.sortOrder,
        status: req.query.status,
        paymentStatus: req.query.paymentStatus,
        guestId: req.query.guestId,
        roomId: req.query.roomId,
        checkInDate: req.query.checkInDate,
        checkOutDate: req.query.checkOutDate
      };

      const result = await BookingService.getAllBookings(options);
      res.status(200).json({
        success: true,
        message: 'Bookings retrieved successfully',
        data: result.bookings,
        pagination: result.pagination
      });
    } catch (error) {
      logger.error('Error in getAllBookings controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getBookingById(req, res) {
    try {
      const booking = await BookingService.getBookingById(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Booking retrieved successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in getBookingById controller:', error.message);
      const statusCode = error.message === 'Booking not found' ? 404 : 500;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async updateBooking(req, res) {
    try {
      const booking = await BookingService.updateBooking(req.params.id, req.body);
      res.status(200).json({
        success: true,
        message: 'Booking updated successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in updateBooking controller:', error.message);
      const statusCode = error.message === 'Booking not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async cancelBooking(req, res) {
    try {
      const { reason } = req.body;
      if (!reason || reason.trim().length === 0) {
        return res.status(400).json({
          success: false,
          message: 'Cancellation reason is required'
        });
      }

      const booking = await BookingService.cancelBooking(req.params.id, reason.trim());
      res.status(200).json({
        success: true,
        message: 'Booking cancelled successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in cancelBooking controller:', error.message);
      const statusCode = error.message === 'Booking not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async checkInGuest(req, res) {
    try {
      const booking = await BookingService.checkInGuest(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Guest checked in successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in checkInGuest controller:', error.message);
      const statusCode = error.message === 'Booking not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async checkOutGuest(req, res) {
    try {
      const booking = await BookingService.checkOutGuest(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Guest checked out successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in checkOutGuest controller:', error.message);
      const statusCode = error.message === 'Booking not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async addPayment(req, res) {
    try {
      const { amount } = req.body;
      
      if (!amount || amount <= 0) {
        return res.status(400).json({
          success: false,
          message: 'Valid payment amount is required'
        });
      }

      const booking = await BookingService.addPayment(req.params.id, parseFloat(amount));
      res.status(200).json({
        success: true,
        message: 'Payment added successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in addPayment controller:', error.message);
      const statusCode = error.message === 'Booking not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async addService(req, res) {
    try {
      const service = req.body;
      
      if (!service.name || !service.price || !service.quantity) {
        return res.status(400).json({
          success: false,
          message: 'Service name, price, and quantity are required'
        });
      }

      const booking = await BookingService.addService(req.params.id, {
        ...service,
        addedAt: new Date()
      });
      
      res.status(200).json({
        success: true,
        message: 'Service added to booking successfully',
        data: booking
      });
    } catch (error) {
      logger.error('Error in addService controller:', error.message);
      const statusCode = error.message === 'Booking not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async checkRoomAvailability(req, res) {
    try {
      const { roomId, checkInDate, checkOutDate, excludeBookingId } = req.query;
      
      if (!roomId || !checkInDate || !checkOutDate) {
        return res.status(400).json({
          success: false,
          message: 'Room ID, check-in date, and check-out date are required'
        });
      }

      const conflictingBooking = await BookingService.checkRoomAvailability(
        roomId,
        checkInDate,
        checkOutDate,
        excludeBookingId
      );
      
      res.status(200).json({
        success: true,
        message: 'Room availability checked successfully',
        data: {
          isAvailable: !conflictingBooking,
          conflictingBooking: conflictingBooking || null
        }
      });
    } catch (error) {
      logger.error('Error in checkRoomAvailability controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getBookingsByDateRange(req, res) {
    try {
      const { startDate, endDate } = req.query;
      
      if (!startDate || !endDate) {
        return res.status(400).json({
          success: false,
          message: 'Start date and end date are required'
        });
      }

      const bookings = await BookingService.getBookingsByDateRange(
        new Date(startDate),
        new Date(endDate)
      );
      
      res.status(200).json({
        success: true,
        message: 'Bookings retrieved successfully',
        data: bookings
      });
    } catch (error) {
      logger.error('Error in getBookingsByDateRange controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getBookingStats(req, res) {
    try {
      const stats = await BookingService.getBookingStats();
      res.status(200).json({
        success: true,
        message: 'Booking statistics retrieved successfully',
        data: stats
      });
    } catch (error) {
      logger.error('Error in getBookingStats controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getTodayCheckIns(req, res) {
    try {
      const today = new Date();
      const startOfDay = new Date(today.setHours(0, 0, 0, 0));
      const endOfDay = new Date(today.setHours(23, 59, 59, 999));
      
      const bookings = await BookingService.getBookingsByDateRange(startOfDay, endOfDay);
      const checkIns = bookings.filter(booking => 
        booking.status === 'confirmed' && 
        new Date(booking.checkInDate).toDateString() === new Date().toDateString()
      );
      
      res.status(200).json({
        success: true,
        message: 'Today\'s check-ins retrieved successfully',
        data: checkIns
      });
    } catch (error) {
      logger.error('Error in getTodayCheckIns controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getTodayCheckOuts(req, res) {
    try {
      const today = new Date();
      const startOfDay = new Date(today.setHours(0, 0, 0, 0));
      const endOfDay = new Date(today.setHours(23, 59, 59, 999));
      
      const bookings = await BookingService.getBookingsByDateRange(startOfDay, endOfDay);
      const checkOuts = bookings.filter(booking => 
        booking.status === 'checkedIn' && 
        new Date(booking.checkOutDate).toDateString() === new Date().toDateString()
      );
      
      res.status(200).json({
        success: true,
        message: 'Today\'s check-outs retrieved successfully',
        data: checkOuts
      });
    } catch (error) {
      logger.error('Error in getTodayCheckOuts controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }
}

module.exports = new BookingController();