const { GuestService } = require('../services');
const { logger } = require('../utils/logger');

class GuestController {
  async createGuest(req, res) {
    try {
      const guest = await GuestService.createGuest(req.body);
      res.status(201).json({
        success: true,
        message: 'Guest created successfully',
        data: guest
      });
    } catch (error) {
      logger.error('Error in createGuest controller:', error.message);
      res.status(400).json({
        success: false,
        message: error.message
      });
    }
  }

  async getAllGuests(req, res) {
    try {
      const options = {
        page: req.query.page,
        limit: req.query.limit,
        sortBy: req.query.sortBy,
        sortOrder: req.query.sortOrder,
        search: req.query.search,
        type: req.query.type,
        isActive: req.query.isActive !== 'false'
      };

      const result = await GuestService.getAllGuests(options);
      res.status(200).json({
        success: true,
        message: 'Guests retrieved successfully',
        data: result.guests,
        pagination: result.pagination
      });
    } catch (error) {
      logger.error('Error in getAllGuests controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getGuestById(req, res) {
    try {
      const guest = await GuestService.getGuestById(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Guest retrieved successfully',
        data: guest
      });
    } catch (error) {
      logger.error('Error in getGuestById controller:', error.message);
      const statusCode = error.message === 'Guest not found' ? 404 : 500;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async updateGuest(req, res) {
    try {
      const guest = await GuestService.updateGuest(req.params.id, req.body);
      res.status(200).json({
        success: true,
        message: 'Guest updated successfully',
        data: guest
      });
    } catch (error) {
      logger.error('Error in updateGuest controller:', error.message);
      const statusCode = error.message === 'Guest not found' ? 404 : 400;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async deleteGuest(req, res) {
    try {
      await GuestService.deleteGuest(req.params.id);
      res.status(200).json({
        success: true,
        message: 'Guest deleted successfully'
      });
    } catch (error) {
      logger.error('Error in deleteGuest controller:', error.message);
      const statusCode = error.message === 'Guest not found' ? 404 : 500;
      res.status(statusCode).json({
        success: false,
        message: error.message
      });
    }
  }

  async searchGuests(req, res) {
    try {
      const { q } = req.query;
      if (!q || q.trim().length < 2) {
        return res.status(400).json({
          success: false,
          message: 'Search term must be at least 2 characters long'
        });
      }

      const guests = await GuestService.searchGuests(q.trim());
      res.status(200).json({
        success: true,
        message: 'Search completed successfully',
        data: guests
      });
    } catch (error) {
      logger.error('Error in searchGuests controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getGuestsByType(req, res) {
    try {
      const { type } = req.params;
      const validTypes = ['regular', 'vip', 'corporate'];
      
      if (!validTypes.includes(type)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid guest type'
        });
      }

      const guests = await GuestService.getGuestsByType(type);
      res.status(200).json({
        success: true,
        message: `${type} guests retrieved successfully`,
        data: guests
      });
    } catch (error) {
      logger.error('Error in getGuestsByType controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async checkEmailExists(req, res) {
    try {
      const { email } = req.query;
      const { excludeId } = req.query;
      
      if (!email) {
        return res.status(400).json({
          success: false,
          message: 'Email is required'
        });
      }

      const exists = await GuestService.checkEmailExists(email, excludeId);
      res.status(200).json({
        success: true,
        message: 'Email check completed',
        data: { exists }
      });
    } catch (error) {
      logger.error('Error in checkEmailExists controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }

  async getGuestStats(req, res) {
    try {
      const stats = await GuestService.getGuestStats();
      res.status(200).json({
        success: true,
        message: 'Guest statistics retrieved successfully',
        data: stats
      });
    } catch (error) {
      logger.error('Error in getGuestStats controller:', error.message);
      res.status(500).json({
        success: false,
        message: 'Internal server error'
      });
    }
  }
}

module.exports = new GuestController();