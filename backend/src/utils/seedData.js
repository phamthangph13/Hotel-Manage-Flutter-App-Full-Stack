const mongoose = require('mongoose');
const { connectDB } = require('../config/database');
const { Guest, Room, Booking } = require('../models');
const { logger } = require('./logger');

// Sample data
const sampleGuests = [
  {
    firstName: 'John',
    lastName: 'Doe',
    email: 'john.doe@email.com',
    phone: '+1234567890',
    type: 'individual',
    address: '123 Main St, New York, NY',
    nationality: 'American',
    idNumber: 'ID123456789',
    dateOfBirth: new Date('1990-05-15')
  },
  {
    firstName: 'Jane',
    lastName: 'Smith',
    email: 'jane.smith@email.com',
    phone: '+1234567891',
    type: 'business',
    address: '456 Business Ave, Los Angeles, CA',
    nationality: 'American',
    idNumber: 'ID987654321',
    dateOfBirth: new Date('1985-08-22')
  },
  {
    firstName: 'Alice',
    lastName: 'Johnson',
    email: 'alice.johnson@email.com',
    phone: '+1234567892',
    type: 'individual',
    address: '789 Oak St, Chicago, IL',
    nationality: 'Canadian',
    idNumber: 'ID456789123',
    dateOfBirth: new Date('1992-12-03')
  },
  {
    firstName: 'Bob',
    lastName: 'Wilson',
    email: 'bob.wilson@email.com',
    phone: '+1234567893',
    type: 'group',
    address: '321 Pine St, Miami, FL',
    nationality: 'British',
    idNumber: 'ID789123456',
    dateOfBirth: new Date('1988-03-18')
  },
  {
    firstName: 'Emma',
    lastName: 'Brown',
    email: 'emma.brown@email.com',
    phone: '+1234567894',
    type: 'individual',
    address: '654 Elm St, Seattle, WA',
    nationality: 'Australian',
    idNumber: 'ID321654987',
    dateOfBirth: new Date('1995-07-11')
  }
];

const sampleRooms = [
  {
    roomNumber: '101',
    type: 'single',
    status: 'available',
    pricePerNight: 100,
    capacity: 1,
    amenities: ['WiFi', 'TV', 'Air Conditioning'],
    description: 'Comfortable single room with modern amenities',
    floor: 1,
    images: ['https://example.com/room101-1.jpg', 'https://example.com/room101-2.jpg']
  },
  {
    roomNumber: '102',
    type: 'double',
    status: 'available',
    pricePerNight: 150,
    capacity: 2,
    amenities: ['WiFi', 'TV', 'Air Conditioning', 'Mini Bar'],
    description: 'Spacious double room perfect for couples',
    floor: 1,
    images: ['https://example.com/room102-1.jpg']
  },
  {
    roomNumber: '201',
    type: 'suite',
    status: 'available',
    pricePerNight: 300,
    capacity: 4,
    amenities: ['WiFi', 'TV', 'Air Conditioning', 'Mini Bar', 'Jacuzzi', 'Balcony'],
    description: 'Luxury suite with premium amenities and city view',
    floor: 2,
    images: ['https://example.com/room201-1.jpg', 'https://example.com/room201-2.jpg', 'https://example.com/room201-3.jpg']
  },
  {
    roomNumber: '202',
    type: 'deluxe',
    status: 'occupied',
    pricePerNight: 250,
    capacity: 3,
    amenities: ['WiFi', 'TV', 'Air Conditioning', 'Mini Bar', 'Room Service'],
    description: 'Deluxe room with enhanced comfort and services',
    floor: 2,
    images: ['https://example.com/room202-1.jpg']
  },
  {
    roomNumber: '301',
    type: 'family',
    status: 'available',
    pricePerNight: 200,
    capacity: 6,
    amenities: ['WiFi', 'TV', 'Air Conditioning', 'Kitchenette', 'Sofa Bed'],
    description: 'Family room with separate sleeping areas and kitchenette',
    floor: 3,
    images: ['https://example.com/room301-1.jpg', 'https://example.com/room301-2.jpg']
  },
  {
    roomNumber: '302',
    type: 'single',
    status: 'maintenance',
    pricePerNight: 100,
    capacity: 1,
    amenities: ['WiFi', 'TV', 'Air Conditioning'],
    description: 'Single room currently under maintenance',
    floor: 3,
    images: ['https://example.com/room302-1.jpg']
  }
];

const createSampleBookings = (guests, rooms) => {
  const today = new Date();
  const tomorrow = new Date(today);
  tomorrow.setDate(tomorrow.getDate() + 1);
  const nextWeek = new Date(today);
  nextWeek.setDate(nextWeek.getDate() + 7);
  const nextMonth = new Date(today);
  nextMonth.setMonth(nextMonth.getMonth() + 1);

  return [
    {
      guestId: guests[0]._id,
      roomId: rooms[1]._id, // Room 102
      checkInDate: today,
      checkOutDate: new Date(today.getTime() + 3 * 24 * 60 * 60 * 1000), // 3 days
      numberOfGuests: 2,
      totalAmount: 450, // 3 nights * 150
      paidAmount: 450,
      status: 'checkedIn',
      paymentStatus: 'paid',
      specialRequests: 'Late check-in requested',
      services: [
        {
          name: 'Room Service',
          price: 25,
          quantity: 1,
          addedAt: new Date()
        }
      ],
      checkInTime: new Date()
    },
    {
      guestId: guests[1]._id,
      roomId: rooms[3]._id, // Room 202
      checkInDate: new Date(today.getTime() - 2 * 24 * 60 * 60 * 1000), // 2 days ago
      checkOutDate: new Date(today.getTime() + 1 * 24 * 60 * 60 * 1000), // tomorrow
      numberOfGuests: 2,
      totalAmount: 750, // 3 nights * 250
      paidAmount: 500,
      status: 'checkedIn',
      paymentStatus: 'partial',
      specialRequests: 'Extra towels and pillows',
      services: [
        {
          name: 'Laundry Service',
          price: 15,
          quantity: 2,
          addedAt: new Date()
        },
        {
          name: 'Spa Treatment',
          price: 80,
          quantity: 1,
          addedAt: new Date()
        }
      ],
      checkInTime: new Date(today.getTime() - 2 * 24 * 60 * 60 * 1000)
    },
    {
      guestId: guests[2]._id,
      roomId: rooms[0]._id, // Room 101
      checkInDate: tomorrow,
      checkOutDate: new Date(tomorrow.getTime() + 2 * 24 * 60 * 60 * 1000), // 2 days
      numberOfGuests: 1,
      totalAmount: 200, // 2 nights * 100
      paidAmount: 100,
      status: 'confirmed',
      paymentStatus: 'partial',
      specialRequests: 'Quiet room preferred'
    },
    {
      guestId: guests[3]._id,
      roomId: rooms[2]._id, // Room 201 (Suite)
      checkInDate: nextWeek,
      checkOutDate: new Date(nextWeek.getTime() + 5 * 24 * 60 * 60 * 1000), // 5 days
      numberOfGuests: 4,
      totalAmount: 1500, // 5 nights * 300
      paidAmount: 0,
      status: 'confirmed',
      paymentStatus: 'pending',
      specialRequests: 'Anniversary celebration - need champagne and flowers',
      services: [
        {
          name: 'Champagne Package',
          price: 50,
          quantity: 1,
          addedAt: new Date()
        },
        {
          name: 'Flower Arrangement',
          price: 35,
          quantity: 1,
          addedAt: new Date()
        }
      ]
    },
    {
      guestId: guests[4]._id,
      roomId: rooms[4]._id, // Room 301 (Family)
      checkInDate: nextMonth,
      checkOutDate: new Date(nextMonth.getTime() + 7 * 24 * 60 * 60 * 1000), // 7 days
      numberOfGuests: 5,
      totalAmount: 1400, // 7 nights * 200
      paidAmount: 300,
      status: 'confirmed',
      paymentStatus: 'partial',
      specialRequests: 'Family vacation - need extra bed for child'
    }
  ];
};

const seedDatabase = async () => {
  try {
    logger.info('🌱 Starting database seeding...');
    
    // Connect to database
    await connectDB();
    
    // Clear existing data
    logger.info('🗑️  Clearing existing data...');
    await Promise.all([
      Booking.deleteMany({}),
      Guest.deleteMany({}),
      Room.deleteMany({})
    ]);
    
    // Create guests
    logger.info('👥 Creating sample guests...');
    const createdGuests = await Guest.insertMany(sampleGuests);
    logger.success(`✅ Created ${createdGuests.length} guests`);
    
    // Create rooms
    logger.info('🏨 Creating sample rooms...');
    const createdRooms = await Room.insertMany(sampleRooms);
    logger.success(`✅ Created ${createdRooms.length} rooms`);
    
    // Create bookings
    logger.info('📅 Creating sample bookings...');
    const sampleBookings = createSampleBookings(createdGuests, createdRooms);
    const createdBookings = await Booking.insertMany(sampleBookings);
    logger.success(`✅ Created ${createdBookings.length} bookings`);
    
    // Update room statuses based on bookings
    logger.info('🔄 Updating room statuses...');
    const occupiedRoomIds = createdBookings
      .filter(booking => booking.status === 'checkedIn')
      .map(booking => booking.roomId);
    
    await Room.updateMany(
      { _id: { $in: occupiedRoomIds } },
      { status: 'occupied' }
    );
    
    logger.success('🎉 Database seeding completed successfully!');
    logger.info('📊 Summary:');
    logger.info(`   - Guests: ${createdGuests.length}`);
    logger.info(`   - Rooms: ${createdRooms.length}`);
    logger.info(`   - Bookings: ${createdBookings.length}`);
    logger.info('🚀 You can now start testing the API!');
    
  } catch (error) {
    logger.error('❌ Error seeding database:', error.message);
    logger.error(error.stack);
  } finally {
    // Close database connection
    await mongoose.connection.close();
    logger.info('🔌 Database connection closed');
    process.exit(0);
  }
};

// Run seeding if this file is executed directly
if (require.main === module) {
  seedDatabase();
}

module.exports = { seedDatabase };