const mongoose = require('mongoose');

const bookingServiceSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Service name is required'],
    trim: true
  },
  price: {
    type: Number,
    required: [true, 'Service price is required'],
    min: [0, 'Price cannot be negative']
  },
  quantity: {
    type: Number,
    required: [true, 'Service quantity is required'],
    min: [1, 'Quantity must be at least 1'],
    default: 1
  },
  addedAt: {
    type: Date,
    default: Date.now
  }
}, {
  _id: true,
  toJSON: {
    virtuals: true,
    transform: function(doc, ret) {
      ret.id = ret._id;
      delete ret._id;
      return ret;
    }
  }
});

// Virtual for total price of service
bookingServiceSchema.virtual('totalPrice').get(function() {
  return this.price * this.quantity;
});

const bookingSchema = new mongoose.Schema({
  guestId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Guest',
    required: [true, 'Guest ID is required']
  },
  roomId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Room',
    required: [true, 'Room ID is required']
  },
  checkInDate: {
    type: Date,
    required: [true, 'Check-in date is required'],
    validate: {
      validator: function(value) {
        // Only validate for new bookings, not updates
        if (this.isNew) {
          return value >= new Date().setHours(0, 0, 0, 0);
        }
        return true;
      },
      message: 'Check-in date cannot be in the past'
    }
  },
  checkOutDate: {
    type: Date,
    required: [true, 'Check-out date is required'],
    validate: {
      validator: function(value) {
        // Compare only dates, not time
        const checkInDateOnly = new Date(this.checkInDate.getFullYear(), this.checkInDate.getMonth(), this.checkInDate.getDate());
        const checkOutDateOnly = new Date(value.getFullYear(), value.getMonth(), value.getDate());
        return checkOutDateOnly > checkInDateOnly;
      },
      message: 'Check-out date must be after check-in date'
    }
  },
  numberOfGuests: {
    type: Number,
    required: [true, 'Number of guests is required'],
    min: [1, 'Number of guests must be at least 1'],
    max: [10, 'Number of guests cannot exceed 10']
  },
  totalAmount: {
    type: Number,
    required: [true, 'Total amount is required'],
    min: [0, 'Total amount cannot be negative']
  },
  paidAmount: {
    type: Number,
    default: 0,
    min: [0, 'Paid amount cannot be negative']
  },
  status: {
    type: String,
    enum: ['pending', 'confirmed', 'checkedIn', 'checkedOut', 'cancelled', 'noShow'],
    default: 'pending'
  },
  paymentStatus: {
    type: String,
    enum: ['pending', 'partial', 'paid', 'refunded'],
    default: 'pending'
  },
  specialRequests: {
    type: String,
    trim: true,
    maxlength: [500, 'Special requests cannot exceed 500 characters']
  },
  services: [bookingServiceSchema],
  checkInTime: {
    type: Date
  },
  checkOutTime: {
    type: Date
  },
  cancellationReason: {
    type: String,
    trim: true
  },
  cancellationDate: {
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

// Virtuals
bookingSchema.virtual('numberOfNights').get(function() {
  const timeDiff = this.checkOutDate.getTime() - this.checkInDate.getTime();
  return Math.ceil(timeDiff / (1000 * 3600 * 24));
});

bookingSchema.virtual('remainingAmount').get(function() {
  return Math.max(0, this.totalAmount - this.paidAmount);
});

bookingSchema.virtual('isFullyPaid').get(function() {
  return this.paidAmount >= this.totalAmount;
});

bookingSchema.virtual('servicesTotal').get(function() {
  return this.services.reduce((total, service) => total + service.totalPrice, 0);
});

bookingSchema.virtual('guest', {
  ref: 'Guest',
  localField: 'guestId',
  foreignField: '_id',
  justOne: true
});

bookingSchema.virtual('room', {
  ref: 'Room',
  localField: 'roomId',
  foreignField: '_id',
  justOne: true
});

// Indexes
bookingSchema.index({ guestId: 1 });
bookingSchema.index({ roomId: 1 });
bookingSchema.index({ status: 1 });
bookingSchema.index({ paymentStatus: 1 });
bookingSchema.index({ checkInDate: 1 });
bookingSchema.index({ checkOutDate: 1 });
bookingSchema.index({ createdAt: -1 });

// Compound indexes
bookingSchema.index({ checkInDate: 1, checkOutDate: 1 });
bookingSchema.index({ roomId: 1, checkInDate: 1, checkOutDate: 1 });
bookingSchema.index({ status: 1, checkInDate: 1 });

// Instance methods
bookingSchema.methods.getDisplayStatus = function() {
  const statusMap = {
    pending: 'Pending',
    confirmed: 'Confirmed',
    checkedIn: 'Checked In',
    checkedOut: 'Checked Out',
    cancelled: 'Cancelled',
    noShow: 'No Show'
  };
  return statusMap[this.status] || 'Pending';
};

bookingSchema.methods.getDisplayPaymentStatus = function() {
  const statusMap = {
    pending: 'Pending',
    partial: 'Partial',
    paid: 'Paid',
    refunded: 'Refunded'
  };
  return statusMap[this.paymentStatus] || 'Pending';
};

bookingSchema.methods.addService = function(service) {
  this.services.push(service);
  return this.save();
};

bookingSchema.methods.removeService = function(serviceId) {
  this.services.id(serviceId).remove();
  return this.save();
};

bookingSchema.methods.checkIn = function() {
  this.status = 'checkedIn';
  this.checkInTime = new Date();
  return this.save();
};

bookingSchema.methods.checkOut = function() {
  this.status = 'checkedOut';
  this.checkOutTime = new Date();
  return this.save();
};

bookingSchema.methods.cancel = function(reason) {
  this.status = 'cancelled';
  this.cancellationReason = reason;
  this.cancellationDate = new Date();
  return this.save();
};

bookingSchema.methods.addPayment = function(amount) {
  this.paidAmount += amount;
  if (this.paidAmount >= this.totalAmount) {
    this.paymentStatus = 'paid';
  } else if (this.paidAmount > 0) {
    this.paymentStatus = 'partial';
  }
  return this.save();
};

// Static methods
bookingSchema.statics.findByDateRange = function(startDate, endDate) {
  return this.find({
    $or: [
      {
        checkInDate: {
          $gte: startDate,
          $lte: endDate
        }
      },
      {
        checkOutDate: {
          $gte: startDate,
          $lte: endDate
        }
      },
      {
        checkInDate: { $lte: startDate },
        checkOutDate: { $gte: endDate }
      }
    ]
  });
};

bookingSchema.statics.findActiveBookings = function() {
  return this.find({
    status: { $in: ['confirmed', 'checkedIn'] }
  });
};

bookingSchema.statics.findByGuest = function(guestId) {
  return this.find({ guestId }).populate('room');
};

bookingSchema.statics.findByRoom = function(roomId) {
  return this.find({ roomId }).populate('guest');
};

module.exports = mongoose.model('Booking', bookingSchema);