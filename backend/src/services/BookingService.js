const { Booking, Room, Guest } = require('../models');
const { logger } = require('../utils/logger');

class BookingService {
  async createBooking(bookingData) {
    try {
      // Validate guest exists
      const guest = await Guest.findById(bookingData.guestId);
      if (!guest) {
        throw new Error('Guest not found');
      }

      // Validate room exists and is available
      const room = await Room.findById(bookingData.roomId);
      if (!room) {
        throw new Error('Room not found');
      }

      if (room.status !== 'available') {
        throw new Error('Room is not available');
      }

      // Check room capacity
      if (bookingData.numberOfGuests > room.capacity) {
        throw new Error('Number of guests exceeds room capacity');
      }

      // Check for conflicting bookings
      const conflictingBooking = await this.checkRoomAvailability(
        bookingData.roomId,
        bookingData.checkInDate,
        bookingData.checkOutDate
      );

      if (conflictingBooking) {
        throw new Error('Room is already booked for the selected dates');
      }

      // Calculate total amount
      const numberOfNights = Math.ceil(
        (new Date(bookingData.checkOutDate) - new Date(bookingData.checkInDate)) / (1000 * 60 * 60 * 24)
      );
      const roomTotal = numberOfNights * room.pricePerNight;
      const servicesTotal = (bookingData.services || []).reduce(
        (total, service) => total + (service.price * service.quantity), 0
      );
      
      bookingData.totalAmount = roomTotal + servicesTotal;

      const booking = new Booking(bookingData);
      await booking.save();

      // Update room status to reserved
      await Room.findByIdAndUpdate(bookingData.roomId, { status: 'reserved' });

      logger.info('Booking created successfully', { bookingId: booking._id });
      return await this.getBookingById(booking._id);
    } catch (error) {
      logger.error('Error creating booking:', error.message);
      throw error;
    }
  }

  async getAllBookings(options = {}) {
    try {
      const {
        page = 1,
        limit = 10,
        sortBy = 'createdAt',
        sortOrder = 'desc',
        status = '',
        paymentStatus = '',
        guestId = '',
        roomId = '',
        checkInDate = '',
        checkOutDate = ''
      } = options;

      const query = {};

      // Filter by status
      if (status) {
        query.status = status;
      }

      // Filter by payment status
      if (paymentStatus) {
        query.paymentStatus = paymentStatus;
      }

      // Filter by guest
      if (guestId) {
        query.guestId = guestId;
      }

      // Filter by room
      if (roomId) {
        query.roomId = roomId;
      }

      // Filter by date range
      if (checkInDate || checkOutDate) {
        query.$or = [];
        if (checkInDate) {
          query.$or.push({
            checkInDate: { $gte: new Date(checkInDate) }
          });
        }
        if (checkOutDate) {
          query.$or.push({
            checkOutDate: { $lte: new Date(checkOutDate) }
          });
        }
      }

      const skip = (page - 1) * limit;
      const sortOptions = { [sortBy]: sortOrder === 'desc' ? -1 : 1 };

      const [bookings, total] = await Promise.all([
        Booking.find(query)
          .populate('guestId', 'firstName lastName email phone type')
          .populate('roomId', 'roomNumber type pricePerNight floor')
          .sort(sortOptions)
          .skip(skip)
          .limit(parseInt(limit)),
        Booking.countDocuments(query)
      ]);

      return {
        bookings,
        pagination: {
          currentPage: parseInt(page),
          totalPages: Math.ceil(total / limit),
          totalItems: total,
          itemsPerPage: parseInt(limit)
        }
      };
    } catch (error) {
      logger.error('Error fetching bookings:', error.message);
      throw error;
    }
  }

  async getBookingById(bookingId) {
    try {
      const booking = await Booking.findById(bookingId)
        .populate('guestId')
        .populate('roomId');
      
      if (!booking) {
        throw new Error('Booking not found');
      }
      
      return booking;
    } catch (error) {
      logger.error('Error fetching booking by ID:', error.message);
      throw error;
    }
  }

  async updateBooking(bookingId, updateData) {
    try {
      const booking = await Booking.findById(bookingId);
      if (!booking) {
        throw new Error('Booking not found');
      }

      // If dates are being updated, check availability
      if (updateData.checkInDate || updateData.checkOutDate) {
        const checkInDate = updateData.checkInDate || booking.checkInDate;
        const checkOutDate = updateData.checkOutDate || booking.checkOutDate;
        const roomId = updateData.roomId || booking.roomId;

        const conflictingBooking = await this.checkRoomAvailability(
          roomId,
          checkInDate,
          checkOutDate,
          bookingId
        );

        if (conflictingBooking) {
          throw new Error('Room is already booked for the selected dates');
        }
      }

      // Recalculate total if necessary
      if (updateData.checkInDate || updateData.checkOutDate || updateData.services) {
        const room = await Room.findById(updateData.roomId || booking.roomId);
        const checkInDate = updateData.checkInDate || booking.checkInDate;
        const checkOutDate = updateData.checkOutDate || booking.checkOutDate;
        
        const numberOfNights = Math.ceil(
          (new Date(checkOutDate) - new Date(checkInDate)) / (1000 * 60 * 60 * 24)
        );
        const roomTotal = numberOfNights * room.pricePerNight;
        const services = updateData.services || booking.services;
        const servicesTotal = services.reduce(
          (total, service) => total + (service.price * service.quantity), 0
        );
        
        updateData.totalAmount = roomTotal + servicesTotal;
      }

      const updatedBooking = await Booking.findByIdAndUpdate(
        bookingId,
        { ...updateData, updatedAt: new Date() },
        { new: true, runValidators: true }
      ).populate('guestId').populate('roomId');
      
      logger.info('Booking updated successfully', { bookingId });
      return updatedBooking;
    } catch (error) {
      logger.error('Error updating booking:', error.message);
      throw error;
    }
  }

  async cancelBooking(bookingId, reason) {
    try {
      const booking = await Booking.findById(bookingId);
      if (!booking) {
        throw new Error('Booking not found');
      }

      if (booking.status === 'cancelled') {
        throw new Error('Booking is already cancelled');
      }

      if (booking.status === 'checkedOut') {
        throw new Error('Cannot cancel a completed booking');
      }

      await booking.cancel(reason);

      // Update room status back to available if it was reserved
      const room = await Room.findById(booking.roomId);
      if (room && room.status === 'reserved') {
        await Room.findByIdAndUpdate(booking.roomId, { status: 'available' });
      }

      logger.info('Booking cancelled successfully', { bookingId, reason });
      return booking;
    } catch (error) {
      logger.error('Error cancelling booking:', error.message);
      throw error;
    }
  }

  async checkInGuest(bookingId) {
    try {
      const booking = await Booking.findById(bookingId);
      if (!booking) {
        throw new Error('Booking not found');
      }

      if (booking.status !== 'confirmed') {
        throw new Error('Booking must be confirmed before check-in');
      }

      await booking.checkIn();

      // Update room status to occupied
      await Room.findByIdAndUpdate(booking.roomId, { status: 'occupied' });

      logger.info('Guest checked in successfully', { bookingId });
      return booking;
    } catch (error) {
      logger.error('Error checking in guest:', error.message);
      throw error;
    }
  }

  async checkOutGuest(bookingId) {
    try {
      const booking = await Booking.findById(bookingId);
      if (!booking) {
        throw new Error('Booking not found');
      }

      if (booking.status !== 'checkedIn') {
        throw new Error('Guest must be checked in before check-out');
      }

      await booking.checkOut();

      // Update room status to cleaning
      await Room.findByIdAndUpdate(booking.roomId, { status: 'cleaning' });

      logger.info('Guest checked out successfully', { bookingId });
      return booking;
    } catch (error) {
      logger.error('Error checking out guest:', error.message);
      throw error;
    }
  }

  async addPayment(bookingId, amount) {
    try {
      const booking = await Booking.findById(bookingId);
      if (!booking) {
        throw new Error('Booking not found');
      }

      if (amount <= 0) {
        throw new Error('Payment amount must be greater than 0');
      }

      if (booking.paidAmount + amount > booking.totalAmount) {
        throw new Error('Payment amount exceeds remaining balance');
      }

      await booking.addPayment(amount);

      logger.info('Payment added successfully', { bookingId, amount });
      return booking;
    } catch (error) {
      logger.error('Error adding payment:', error.message);
      throw error;
    }
  }

  async addService(bookingId, service) {
    try {
      const booking = await Booking.findById(bookingId);
      if (!booking) {
        throw new Error('Booking not found');
      }

      await booking.addService(service);

      // Recalculate total amount
      const servicesTotal = booking.services.reduce(
        (total, s) => total + (s.price * s.quantity), 0
      );
      const room = await Room.findById(booking.roomId);
      const roomTotal = booking.numberOfNights * room.pricePerNight;
      
      booking.totalAmount = roomTotal + servicesTotal;
      await booking.save();

      logger.info('Service added to booking', { bookingId, serviceId: service.id });
      return booking;
    } catch (error) {
      logger.error('Error adding service to booking:', error.message);
      throw error;
    }
  }

  async checkRoomAvailability(roomId, checkInDate, checkOutDate, excludeBookingId = null) {
    try {
      const query = {
        roomId,
        status: { $in: ['confirmed', 'checkedIn'] },
        $or: [
          {
            checkInDate: {
              $lt: new Date(checkOutDate),
              $gte: new Date(checkInDate)
            }
          },
          {
            checkOutDate: {
              $gt: new Date(checkInDate),
              $lte: new Date(checkOutDate)
            }
          },
          {
            checkInDate: { $lte: new Date(checkInDate) },
            checkOutDate: { $gte: new Date(checkOutDate) }
          }
        ]
      };

      if (excludeBookingId) {
        query._id = { $ne: excludeBookingId };
      }

      const conflictingBooking = await Booking.findOne(query);
      return conflictingBooking;
    } catch (error) {
      logger.error('Error checking room availability:', error.message);
      throw error;
    }
  }

  async getBookingsByDateRange(startDate, endDate) {
    try {
      const bookings = await Booking.findByDateRange(startDate, endDate)
        .populate('guestId', 'firstName lastName email')
        .populate('roomId', 'roomNumber type')
        .sort({ checkInDate: 1 });
      
      return bookings;
    } catch (error) {
      logger.error('Error fetching bookings by date range:', error.message);
      throw error;
    }
  }

  async getBookingStats() {
    try {
      const today = new Date();
      const startOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);
      const startOfYear = new Date(today.getFullYear(), 0, 1);

      const [statusStats, monthlyBookings, yearlyRevenue, todayCheckIns, todayCheckOuts] = await Promise.all([
        Booking.aggregate([
          {
            $group: {
              _id: '$status',
              count: { $sum: 1 }
            }
          }
        ]),
        Booking.countDocuments({
          createdAt: { $gte: startOfMonth }
        }),
        Booking.aggregate([
          {
            $match: {
              createdAt: { $gte: startOfYear },
              paymentStatus: 'paid'
            }
          },
          {
            $group: {
              _id: null,
              totalRevenue: { $sum: '$totalAmount' }
            }
          }
        ]),
        Booking.countDocuments({
          checkInDate: {
            $gte: new Date(today.setHours(0, 0, 0, 0)),
            $lt: new Date(today.setHours(23, 59, 59, 999))
          },
          status: 'confirmed'
        }),
        Booking.countDocuments({
          checkOutDate: {
            $gte: new Date(today.setHours(0, 0, 0, 0)),
            $lt: new Date(today.setHours(23, 59, 59, 999))
          },
          status: 'checkedIn'
        })
      ]);

      return {
        bookingsByStatus: statusStats.reduce((acc, stat) => {
          acc[stat._id] = stat.count;
          return acc;
        }, {}),
        monthlyBookings,
        yearlyRevenue: yearlyRevenue[0]?.totalRevenue || 0,
        todayCheckIns,
        todayCheckOuts
      };
    } catch (error) {
      logger.error('Error fetching booking stats:', error.message);
      throw error;
    }
  }
}

module.exports = new BookingService();