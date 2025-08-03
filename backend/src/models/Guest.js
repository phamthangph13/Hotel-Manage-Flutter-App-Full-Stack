const mongoose = require('mongoose');

const guestSchema = new mongoose.Schema({
  firstName: {
    type: String,
    required: [true, 'First name is required'],
    trim: true,
    maxlength: [50, 'First name cannot exceed 50 characters']
  },
  lastName: {
    type: String,
    required: [true, 'Last name is required'],
    trim: true,
    maxlength: [50, 'Last name cannot exceed 50 characters']
  },
  email: {
    type: String,
    required: [true, 'Email is required'],
    lowercase: true,
    trim: true,
    match: [/^[^\s@]+@[^\s@]+\.[^\s@]+$/, 'Please provide a valid email']
  },
  phone: {
    type: String,
    required: [true, 'Phone number is required'],
    trim: true,
    match: [/^[+]?[0-9\s\-\(\)]{10,15}$/, 'Please provide a valid phone number']
  },
  address: {
    type: String,
    trim: true,
    maxlength: [200, 'Address cannot exceed 200 characters']
  },
  nationality: {
    type: String,
    trim: true,
    maxlength: [50, 'Nationality cannot exceed 50 characters']
  },
  idNumber: {
    type: String,
    trim: true,
    maxlength: [50, 'ID number cannot exceed 50 characters']
  },
  dateOfBirth: {
    type: Date,
    validate: {
      validator: function(value) {
        return !value || value < new Date();
      },
      message: 'Date of birth cannot be in the future'
    }
  },
  type: {
    type: String,
    enum: ['individual', 'business', 'group'],
    default: 'individual'
  },
  isActive: {
    type: Boolean,
    default: true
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

// Virtual for full name
guestSchema.virtual('fullName').get(function() {
  return `${this.firstName} ${this.lastName}`;
});

// Indexes
guestSchema.index({ email: 1 }, { unique: true });
guestSchema.index({ phone: 1 });
guestSchema.index({ type: 1 });
guestSchema.index({ createdAt: -1 });

// Pre-save middleware
guestSchema.pre('save', function(next) {
  if (this.isModified('email')) {
    this.email = this.email.toLowerCase();
  }
  next();
});

// Instance methods
guestSchema.methods.getDisplayType = function() {
  const typeMap = {
    individual: 'Individual',
    business: 'Business',
    group: 'Group'
  };
  return typeMap[this.type] || 'Individual';
};

guestSchema.methods.toSafeObject = function() {
  const obj = this.toObject();
  delete obj.idNumber; // Remove sensitive data
  return obj;
};

module.exports = mongoose.model('Guest', guestSchema);