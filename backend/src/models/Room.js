const mongoose = require('mongoose');

const roomSchema = new mongoose.Schema({
  roomNumber: {
    type: String,
    required: [true, 'Room number is required'],
    trim: true,
    maxlength: [10, 'Room number cannot exceed 10 characters']
  },
  type: {
    type: String,
    enum: ['standard', 'deluxe', 'suite', 'presidential'],
    required: [true, 'Room type is required'],
    default: 'standard'
  },
  status: {
    type: String,
    enum: ['available', 'occupied', 'maintenance', 'cleaning', 'reserved'],
    default: 'available'
  },
  pricePerNight: {
    type: Number,
    required: [true, 'Price per night is required'],
    min: [0, 'Price cannot be negative'],
    validate: {
      validator: function(value) {
        return value > 0;
      },
      message: 'Price per night must be greater than 0'
    }
  },
  capacity: {
    type: Number,
    required: [true, 'Room capacity is required'],
    min: [1, 'Capacity must be at least 1'],
    max: [10, 'Capacity cannot exceed 10']
  },
  amenities: [{
    type: String,
    trim: true
  }],
  description: {
    type: String,
    trim: true,
    maxlength: [500, 'Description cannot exceed 500 characters']
  },
  images: [{
    type: String,
    trim: true
  }],
  floor: {
    type: Number,
    required: [true, 'Floor number is required'],
    min: [1, 'Floor must be at least 1'],
    max: [50, 'Floor cannot exceed 50']
  },
  isActive: {
    type: Boolean,
    default: true
  },
  lastCleaned: {
    type: Date
  },
  lastMaintenance: {
    type: Date
  }
}, {
  timestamps: true,
  toJSON: {
    virtuals: true,
    transform: function(doc, ret) {
      ret.id = ret._id;
      delete ret._id;
      delete ret.__v;
      return ret;
    }
  },
  toObject: {
    virtuals: true
  }
});

// Virtual for room display name
roomSchema.virtual('displayName').get(function() {
  return `Room ${this.roomNumber} (${this.getDisplayType()})`;
});

// Virtual for availability status
roomSchema.virtual('isAvailable').get(function() {
  return this.status === 'available' && this.isActive;
});

// Indexes
roomSchema.index({ roomNumber: 1 }, { unique: true });
roomSchema.index({ type: 1 });
roomSchema.index({ status: 1 });
roomSchema.index({ floor: 1 });
roomSchema.index({ pricePerNight: 1 });
roomSchema.index({ capacity: 1 });
roomSchema.index({ isActive: 1 });

// Compound indexes
roomSchema.index({ status: 1, type: 1 });
roomSchema.index({ floor: 1, roomNumber: 1 });

// Instance methods
roomSchema.methods.getDisplayType = function() {
  const typeMap = {
    standard: 'Standard',
    deluxe: 'Deluxe',
    suite: 'Suite',
    presidential: 'Presidential'
  };
  return typeMap[this.type] || 'Standard';
};

roomSchema.methods.getDisplayStatus = function() {
  const statusMap = {
    available: 'Available',
    occupied: 'Occupied',
    maintenance: 'Maintenance',
    cleaning: 'Cleaning',
    reserved: 'Reserved'
  };
  return statusMap[this.status] || 'Available';
};

roomSchema.methods.updateStatus = function(newStatus) {
  const validStatuses = ['available', 'occupied', 'maintenance', 'cleaning', 'reserved'];
  if (validStatuses.includes(newStatus)) {
    this.status = newStatus;
    return this.save();
  }
  throw new Error('Invalid room status');
};

roomSchema.methods.markCleaned = function() {
  this.lastCleaned = new Date();
  if (this.status === 'cleaning') {
    this.status = 'available';
  }
  return this.save();
};

roomSchema.methods.markMaintenance = function() {
  this.lastMaintenance = new Date();
  this.status = 'maintenance';
  return this.save();
};

// Static methods
roomSchema.statics.findAvailable = function(checkIn, checkOut, capacity) {
  const query = {
    status: 'available',
    isActive: true
  };
  
  if (capacity) {
    query.capacity = { $gte: capacity };
  }
  
  return this.find(query);
};

roomSchema.statics.findByType = function(type) {
  return this.find({ type, isActive: true });
};

roomSchema.statics.findByFloor = function(floor) {
  return this.find({ floor, isActive: true });
};

module.exports = mongoose.model('Room', roomSchema);