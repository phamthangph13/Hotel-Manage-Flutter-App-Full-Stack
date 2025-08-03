const { RoomService } = require('../services');
const { logger } = require('../utils/logger');

class RoomController {
  async createRoom(req, res) {
    try {
      const room = await RoomService.createRoom(req.body);
      res.status(201).json({
        success: true,
        message: 'Room created successfully',
        data: room
      });
    } catch (error) {
      logger.error('Error in createRoom controller:', error.message);
      res.status(400).json({
        success: false,
        message: error.message
      });
    }
  }

  async getAllRooms(req, res) {
    try {
      const options = {
        page: req.query.page,
        limit: req.query.limit,
        sortBy: req.query.sortBy,
        sortOrder: req.query.sortOrder,
        type: req.query.type,
        status: req.query.status,
        floor: req.query.floor,
        minPrice: req.query.minPrice,
        maxPrice: req.query.maxPrice,
        capacity: req.query.capacity,
        isActive: req.query.isActive !== 'false'
      };

      const result = await RoomService.getAllRooms(options);
      res.status(200).json({
        success: true,
        message: 'Rooms retrieved successfully',
        data: result.rooms,
        pagination: result.pagination
      });
    } catch (error) {
      logger.error('Error in getAllRooms controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getRoomById(req, res) {
    try {
      const room = await RoomService.getRoomById(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Room retrieved successfully',
        data: room
      });
    } catch (error) {
      logger.error('Error in getRoomById controller:', error.message);
      const statusCode = error.message === 'Room not found' ? 404 : 500;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async updateRoom(req, res) {
    try {
      const room = await RoomService.updateRoom(req.params.id, req.body);
      res.status(200).json({
        success: true,
        message: 'Room updated successfully',
        data: room
      });
    } catch (error) {
      logger.error('Error in updateRoom controller:', error.message);
      const statusCode = error.message === 'Room not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async deleteRoom(req, res) {
    try {
      await RoomService.deleteRoom(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Room deleted successfully'
      });
    } catch (error) {
      logger.error('Error in deleteRoom controller:', error.message);
      const statusCode = error.message === 'Room not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async updateRoomStatus(req, res) {
    try {
      const { status } = req.body;
      if (!status) {
        return res.status(400).json({
          success: false,
          message: 'Status is required'
        });
      }

      const room = await RoomService.updateRoomStatus(req.params.id, status);
      res.status(200).json({
        success: true,
        message: 'Room status updated successfully',
        data: room
      });
    } catch (error) {
      logger.error('Error in updateRoomStatus controller:', error.message);
      const statusCode = error.message === 'Room not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async getAvailableRooms(req, res) {
    try {
      const { checkInDate, checkOutDate, capacity } = req.query;
      
      if (!checkInDate || !checkOutDate) {
        return res.status(400).json({
          success: false,
          message: 'Check-in and check-out dates are required'
        });
      }

      const rooms = await RoomService.getAvailableRooms(
        checkInDate,
        checkOutDate,
        capacity ? parseInt(capacity) : 1
      );
      
      res.status(200).json({
        success: true,
        message: 'Available rooms retrieved successfully',
        data: rooms
      });
    } catch (error) {
      logger.error('Error in getAvailableRooms controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getRoomsByType(req, res) {
    try {
      const { type } = req.params;
      const validTypes = ['standard', 'deluxe', 'suite', 'presidential'];
      
      if (!validTypes.includes(type)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid room type'
        });
      }

      const rooms = await RoomService.getRoomsByType(type);
      res.status(200).json({
        success: true,
        message: `${type} rooms retrieved successfully`,
        data: rooms
      });
    } catch (error) {
      logger.error('Error in getRoomsByType controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getRoomsByFloor(req, res) {
    try {
      const { floor } = req.params;
      const floorNumber = parseInt(floor);
      
      if (isNaN(floorNumber) || floorNumber < 1) {
        return res.status(400).json({
          success: false,
          message: 'Invalid floor number'
        });
      }

      const rooms = await RoomService.getRoomsByFloor(floorNumber);
      res.status(200).json({
        success: true,
        message: `Floor ${floorNumber} rooms retrieved successfully`,
        data: rooms
      });
    } catch (error) {
      logger.error('Error in getRoomsByFloor controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async checkRoomNumberExists(req, res) {
    try {
      const { roomNumber } = req.query;
      const { excludeId } = req.query;
      
      if (!roomNumber) {
        return res.status(400).json({
          success: false,
          message: 'Room number is required'
        });
      }

      const exists = await RoomService.checkRoomNumberExists(roomNumber, excludeId);
      res.status(200).json({
        success: true,
        message: 'Room number check completed',
        data: { exists }
      });
    } catch (error) {
      logger.error('Error in checkRoomNumberExists controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getRoomStats(req, res) {
    try {
      const stats = await RoomService.getRoomStats();
      res.status(200).json({
        success: true,
        message: 'Room statistics retrieved successfully',
        data: stats
      });
    } catch (error) {
      logger.error('Error in getRoomStats controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async markRoomCleaned(req, res) {
    try {
      const room = await RoomService.markRoomCleaned(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Room marked as cleaned successfully',
        data: room
      });
    } catch (error) {
      logger.error('Error in markRoomCleaned controller:', error.message);
      const statusCode = error.message === 'Room not found' ? 404 : 500;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async markRoomMaintenance(req, res) {
    try {
      const room = await RoomService.markRoomMaintenance(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Room marked for maintenance successfully',
        data: room
      });
    } catch (error) {
      logger.error('Error in markRoomMaintenance controller:', error.message);
      const statusCode = error.message === 'Room not found' ? 404 : 500;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }
}

module.exports = new RoomController();