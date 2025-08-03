const { Guest } = require('../models');
const { logger } = require('../utils/logger');

class GuestService {
  async createGuest(guestData) {
    try {
      const guest = new Guest(guestData);
      await guest.save();
      logger.info('Guest created successfully', { guestId: guest._id });
      return guest;
    } catch (error) {
      logger.error('Error creating guest:', error.message);
      throw error;
    }
  }

  async getAllGuests(options = {}) {
    try {
      const {
        page = 1,
        limit = 10,
        sortBy = 'createdAt',
        sortOrder = 'desc',
        search = '',
        type = '',
        isActive = true
      } = options;

      const query = { isActive };

      // Search functionality
      if (search) {
        query.$or = [
          { firstName: { $regex: search, $options: 'i' } },
          { lastName: { $regex: search, $options: 'i' } },
          { email: { $regex: search, $options: 'i' } },
          { phone: { $regex: search, $options: 'i' } }
        ];
      }

      // Filter by type
      if (type) {
        query.type = type;
      }

      const skip = (page - 1) * limit;
      const sortOptions = { [sortBy]: sortOrder === 'desc' ? -1 : 1 };

      const [guests, total] = await Promise.all([
        Guest.find(query)
          .sort(sortOptions)
          .skip(skip)
          .limit(parseInt(limit)),
        Guest.countDocuments(query)
      ]);

      return {
        guests,
        pagination: {
          currentPage: parseInt(page),
          totalPages: Math.ceil(total / limit),
          totalItems: total,
          itemsPerPage: parseInt(limit)
        }
      };
    } catch (error) {
      logger.error('Error fetching guests:', error.message);
      throw error;
    }
  }

  async getGuestById(guestId) {
    try {
      const guest = await Guest.findById(guestId);
      if (!guest) {
        throw new Error('Guest not found');
      }
      return guest;
    } catch (error) {
      logger.error('Error fetching guest by ID:', error.message);
      throw error;
    }
  }

  async updateGuest(guestId, updateData) {
    try {
      const guest = await Guest.findByIdAndUpdate(
        guestId,
        { ...updateData, updatedAt: new Date() },
        { new: true, runValidators: true }
      );
      
      if (!guest) {
        throw new Error('Guest not found');
      }
      
      logger.info('Guest updated successfully', { guestId });
      return guest;
    } catch (error) {
      logger.error('Error updating guest:', error.message);
      throw error;
    }
  }

  async deleteGuest(guestId) {
    try {
      // Soft delete - mark as inactive
      const guest = await Guest.findByIdAndUpdate(
        guestId,
        { isActive: false, updatedAt: new Date() },
        { new: true }
      );
      
      if (!guest) {
        throw new Error('Guest not found');
      }
      
      logger.info('Guest deleted successfully', { guestId });
      return guest;
    } catch (error) {
      logger.error('Error deleting guest:', error.message);
      throw error;
    }
  }

  async searchGuests(searchTerm) {
    try {
      const guests = await Guest.find({
        isActive: true,
        $or: [
          { firstName: { $regex: searchTerm, $options: 'i' } },
          { lastName: { $regex: searchTerm, $options: 'i' } },
          { email: { $regex: searchTerm, $options: 'i' } },
          { phone: { $regex: searchTerm, $options: 'i' } }
        ]
      }).limit(20);
      
      return guests;
    } catch (error) {
      logger.error('Error searching guests:', error.message);
      throw error;
    }
  }

  async getGuestsByType(type) {
    try {
      const guests = await Guest.find({ type, isActive: true })
        .sort({ createdAt: -1 });
      return guests;
    } catch (error) {
      logger.error('Error fetching guests by type:', error.message);
      throw error;
    }
  }

  async checkEmailExists(email, excludeId = null) {
    try {
      const query = { email: email.toLowerCase(), isActive: true };
      if (excludeId) {
        query._id = { $ne: excludeId };
      }
      
      const guest = await Guest.findOne(query);
      return !!guest;
    } catch (error) {
      logger.error('Error checking email existence:', error.message);
      throw error;
    }
  }

  async getGuestStats() {
    try {
      const stats = await Guest.aggregate([
        {
          $match: { isActive: true }
        },
        {
          $group: {
            _id: '$type',
            count: { $sum: 1 }
          }
        }
      ]);

      const totalGuests = await Guest.countDocuments({ isActive: true });
      const newGuestsThisMonth = await Guest.countDocuments({
        isActive: true,
        createdAt: {
          $gte: new Date(new Date().getFullYear(), new Date().getMonth(), 1)
        }
      });

      return {
        totalGuests,
        newGuestsThisMonth,
        guestsByType: stats.reduce((acc, stat) => {
          acc[stat._id] = stat.count;
          return acc;
        }, {})
      };
    } catch (error) {
      logger.error('Error fetching guest stats:', error.message);
      throw error;
    }
  }
}

module.exports = new GuestService();