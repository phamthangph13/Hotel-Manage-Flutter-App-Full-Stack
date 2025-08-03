const { Room, Booking } = require('../models');
const { logger } = require('../utils/logger');

class RoomService {
  async createRoom(roomData) {
    try {
      const room = new Room(roomData);
      await room.save();
      logger.info('Room created successfully', { roomId: room._id });
      return room;
    } catch (error) {
      logger.error('Error creating room:', error.message);
      throw error;
    }
  }

  async getAllRooms(options = {}) {
    try {
      const {
        page = 1,
        limit = 10,
        sortBy = 'roomNumber',
        sortOrder = 'asc',
        type = '',
        status = '',
        floor = '',
        minPrice = '',
        maxPrice = '',
        capacity = '',
        isActive = true
      } = options;

      const query = { isActive };

      // Filter by type
      if (type) {
        query.type = type;
      }

      // Filter by status
      if (status) {
        query.status = status;
      }

      // Filter by floor
      if (floor) {
        query.floor = parseInt(floor);
      }

      // Filter by price range
      if (minPrice || maxPrice) {
        query.pricePerNight = {};
        if (minPrice) query.pricePerNight.$gte = parseFloat(minPrice);
        if (maxPrice) query.pricePerNight.$lte = parseFloat(maxPrice);
      }

      // Filter by capacity
      if (capacity) {
        query.capacity = { $gte: parseInt(capacity) };
      }

      const skip = (page - 1) * limit;
      const sortOptions = { [sortBy]: sortOrder === 'desc' ? -1 : 1 };

      const [rooms, total] = await Promise.all([
        Room.find(query)
          .sort(sortOptions)
          .skip(skip)
          .limit(parseInt(limit)),
        Room.countDocuments(query)
      ]);

      return {
        rooms,
        pagination: {
          currentPage: parseInt(page),
          totalPages: Math.ceil(total / limit),
          totalItems: total,
          itemsPerPage: parseInt(limit)
        }
      };
    } catch (error) {
      logger.error('Error fetching rooms:', error.message);
      throw error;
    }
  }

  async getRoomById(roomId) {
    try {
      const room = await Room.findById(roomId);
      if (!room) {
        throw new Error('Room not found');
      }
      return room;
    } catch (error) {
      logger.error('Error fetching room by ID:', error.message);
      throw error;
    }
  }

  async updateRoom(roomId, updateData) {
    try {
      const room = await Room.findByIdAndUpdate(
        roomId,
        { ...updateData, updatedAt: new Date() },
        { new: true, runValidators: true }
      );
      
      if (!room) {
        throw new Error('Room not found');
      }
      
      logger.info('Room updated successfully', { roomId });
      return room;
    } catch (error) {
      logger.error('Error updating room:', error.message);
      throw error;
    }
  }

  async deleteRoom(roomId) {
    try {
      // Check if room has active bookings
      const activeBookings = await Booking.find({
        roomId,
        status: { $in: ['confirmed', 'checkedIn'] }
      });

      if (activeBookings.length > 0) {
        throw new Error('Cannot delete room with active bookings');
      }

      // Soft delete - mark as inactive
      const room = await Room.findByIdAndUpdate(
        roomId,
        { isActive: false, updatedAt: new Date() },
        { new: true }
      );
      
      if (!room) {
        throw new Error('Room not found');
      }
      
      logger.info('Room deleted successfully', { roomId });
      return room;
    } catch (error) {
      logger.error('Error deleting room:', error.message);
      throw error;
    }
  }

  async updateRoomStatus(roomId, status) {
    try {
      const validStatuses = ['available', 'occupied', 'maintenance', 'cleaning', 'reserved'];
      if (!validStatuses.includes(status)) {
        throw new Error('Invalid room status');
      }

      const room = await Room.findByIdAndUpdate(
        roomId,
        { status, updatedAt: new Date() },
        { new: true }
      );
      
      if (!room) {
        throw new Error('Room not found');
      }
      
      logger.info('Room status updated successfully', { roomId, status });
      return room;
    } catch (error) {
      logger.error('Error updating room status:', error.message);
      throw error;
    }
  }

  async getAvailableRooms(checkInDate, checkOutDate, capacity = 1) {
    try {
      // Find rooms that are not booked during the specified period
      const bookedRoomIds = await Booking.distinct('roomId', {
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
      });

      const availableRooms = await Room.find({
        _id: { $nin: bookedRoomIds },
        status: 'available',
        capacity: { $gte: capacity },
        isActive: true
      }).sort({ pricePerNight: 1 });

      return availableRooms;
    } catch (error) {
      logger.error('Error fetching available rooms:', error.message);
      throw error;
    }
  }

  async getRoomsByType(type) {
    try {
      const rooms = await Room.find({ type, isActive: true })
        .sort({ roomNumber: 1 });
      return rooms;
    } catch (error) {
      logger.error('Error fetching rooms by type:', error.message);
      throw error;
    }
  }

  async getRoomsByFloor(floor) {
    try {
      const rooms = await Room.find({ floor, isActive: true })
        .sort({ roomNumber: 1 });
      return rooms;
    } catch (error) {
      logger.error('Error fetching rooms by floor:', error.message);
      throw error;
    }
  }

  async checkRoomNumberExists(roomNumber, excludeId = null) {
    try {
      const query = { roomNumber, isActive: true };
      if (excludeId) {
        query._id = { $ne: excludeId };
      }
      
      const room = await Room.findOne(query);
      return !!room;
    } catch (error) {
      logger.error('Error checking room number existence:', error.message);
      throw error;
    }
  }

  async getRoomStats() {
    try {
      const [statusStats, typeStats] = await Promise.all([
        Room.aggregate([
          { $match: { isActive: true } },
          {
            $group: {
              _id: '$status',
              count: { $sum: 1 }
            }
          }
        ]),
        Room.aggregate([
          { $match: { isActive: true } },
          {
            $group: {
              _id: '$type',
              count: { $sum: 1 },
              avgPrice: { $avg: '$pricePerNight' }
            }
          }
        ])
      ]);

      const totalRooms = await Room.countDocuments({ isActive: true });
      const availableRooms = await Room.countDocuments({ 
        status: 'available', 
        isActive: true 
      });
      const occupiedRooms = await Room.countDocuments({ 
        status: 'occupied', 
        isActive: true 
      });

      return {
        totalRooms,
        availableRooms,
        occupiedRooms,
        occupancyRate: totalRooms > 0 ? (occupiedRooms / totalRooms * 100).toFixed(2) : 0,
        roomsByStatus: statusStats.reduce((acc, stat) => {
          acc[stat._id] = stat.count;
          return acc;
        }, {}),
        roomsByType: typeStats.reduce((acc, stat) => {
          acc[stat._id] = {
            count: stat.count,
            avgPrice: Math.round(stat.avgPrice || 0)
          };
          return acc;
        }, {})
      };
    } catch (error) {
      logger.error('Error fetching room stats:', error.message);
      throw error;
    }
  }

  async markRoomCleaned(roomId) {
    try {
      const room = await Room.findById(roomId);
      if (!room) {
        throw new Error('Room not found');
      }

      await room.markCleaned();
      logger.info('Room marked as cleaned', { roomId });
      return room;
    } catch (error) {
      logger.error('Error marking room as cleaned:', error.message);
      throw error;
    }
  }

  async markRoomMaintenance(roomId) {
    try {
      const room = await Room.findById(roomId);
      if (!room) {
        throw new Error('Room not found');
      }

      await room.markMaintenance();
      logger.info('Room marked for maintenance', { roomId });
      return room;
    } catch (error) {
      logger.error('Error marking room for maintenance:', error.message);
      throw error;
    }
  }
}

module.exports = new RoomService();