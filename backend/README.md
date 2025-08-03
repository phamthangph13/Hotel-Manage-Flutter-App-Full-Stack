# Hotel Management Backend API

A robust Node.js backend API for hotel management system with clean architecture, built with Express.js and MongoDB.

## 🚀 Features

- **Clean Architecture**: Well-structured codebase with separation of concerns
- **RESTful API**: Complete CRUD operations for guests, rooms, and bookings
- **MongoDB Integration**: Mongoose ODM with advanced querying and validation
- **Security**: JWT authentication, rate limiting, CORS, and security headers
- **Validation**: Comprehensive input validation with express-validator
- **Error Handling**: Global error handling with detailed error responses
- **Logging**: Colored console logging for development
- **Pagination**: Built-in pagination for all list endpoints
- **Search & Filter**: Advanced search and filtering capabilities
- **Data Seeding**: Sample data for testing and development

## 📁 Project Structure

```
backend/
├── src/
│   ├── config/
│   │   └── database.js          # MongoDB connection configuration
│   ├── controllers/
│   │   ├── GuestController.js   # Guest-related HTTP handlers
│   │   ├── RoomController.js    # Room-related HTTP handlers
│   │   ├── BookingController.js # Booking-related HTTP handlers
│   │   └── index.js            # Controllers export
│   ├── middleware/
│   │   ├── auth.js             # JWT authentication middleware
│   │   ├── errorHandler.js     # Global error handling
│   │   ├── validation.js       # Input validation rules
│   │   └── index.js           # Middleware export
│   ├── models/
│   │   ├── Guest.js           # Guest Mongoose schema
│   │   ├── Room.js            # Room Mongoose schema
│   │   ├── Booking.js         # Booking Mongoose schema
│   │   └── index.js          # Models export
│   ├── routes/
│   │   ├── guestRoutes.js    # Guest API routes
│   │   ├── roomRoutes.js     # Room API routes
│   │   ├── bookingRoutes.js  # Booking API routes
│   │   └── index.js         # Routes export
│   ├── services/
│   │   ├── GuestService.js   # Guest business logic
│   │   ├── RoomService.js    # Room business logic
│   │   ├── BookingService.js # Booking business logic
│   │   └── index.js         # Services export
│   ├── utils/
│   │   ├── logger.js        # Logging utility
│   │   └── seedData.js      # Database seeding script
│   └── app.js              # Express app configuration
├── .env                    # Environment variables
├── server.js              # Server entry point
├── package.json           # Dependencies and scripts
└── README.md             # This file
```

## 🛠️ Installation

1. **Navigate to backend directory**:
   ```bash
   cd backend
   ```

2. **Install dependencies**:
   ```bash
   npm install
   ```

3. **Configure environment variables**:
   Update the `.env` file with your configuration:
   ```env
   PORT=5000
   NODE_ENV=development
   MONGODB_URI=mongodb://localhost:27017/hotel_management
   JWT_SECRET=your_super_secret_jwt_key_here
   JWT_EXPIRES_IN=24h
   CLIENT_URL=http://localhost:3000
   RATE_LIMIT_WINDOW_MS=900000
   RATE_LIMIT_MAX_REQUESTS=100
   BCRYPT_SALT_ROUNDS=12
   ```

4. **Start MongoDB** (make sure MongoDB is running on your system)

5. **Seed the database** (optional):
   ```bash
   npm run seed
   ```

6. **Start the server**:
   ```bash
   # Development mode with auto-restart
   npm run dev
   
   # Production mode
   npm start
   ```

## 📚 API Documentation

### Base URL
```
http://localhost:5000/api
```

### Health Check
```http
GET /api/health
```

### Guests API

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/guests` | Get all guests with pagination |
| GET | `/api/guests/:id` | Get guest by ID |
| GET | `/api/guests/stats` | Get guest statistics |
| GET | `/api/guests/search?q=term` | Search guests |
| GET | `/api/guests/type/:type` | Get guests by type |
| GET | `/api/guests/check-email?email=test@example.com` | Check if email exists |
| POST | `/api/guests` | Create new guest |
| PUT | `/api/guests/:id` | Update guest |
| DELETE | `/api/guests/:id` | Delete guest (soft delete) |

### Rooms API

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/rooms` | Get all rooms with pagination |
| GET | `/api/rooms/:id` | Get room by ID |
| GET | `/api/rooms/stats` | Get room statistics |
| GET | `/api/rooms/available` | Get available rooms |
| GET | `/api/rooms/type/:type` | Get rooms by type |
| GET | `/api/rooms/floor/:floor` | Get rooms by floor |
| GET | `/api/rooms/check-number?roomNumber=101` | Check if room number exists |
| POST | `/api/rooms` | Create new room |
| PUT | `/api/rooms/:id` | Update room |
| PATCH | `/api/rooms/:id/status` | Update room status |
| PATCH | `/api/rooms/:id/cleaned` | Mark room as cleaned |
| PATCH | `/api/rooms/:id/maintenance` | Mark room for maintenance |
| DELETE | `/api/rooms/:id` | Delete room (soft delete) |

### Bookings API

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/bookings` | Get all bookings with pagination |
| GET | `/api/bookings/:id` | Get booking by ID |
| GET | `/api/bookings/stats` | Get booking statistics |
| GET | `/api/bookings/date-range` | Get bookings by date range |
| GET | `/api/bookings/today/checkins` | Get today's check-ins |
| GET | `/api/bookings/today/checkouts` | Get today's check-outs |
| GET | `/api/bookings/check-availability` | Check room availability |
| POST | `/api/bookings` | Create new booking |
| PUT | `/api/bookings/:id` | Update booking |
| PATCH | `/api/bookings/:id/cancel` | Cancel booking |
| PATCH | `/api/bookings/:id/checkin` | Check-in guest |
| PATCH | `/api/bookings/:id/checkout` | Check-out guest |
| POST | `/api/bookings/:id/payment` | Add payment |
| POST | `/api/bookings/:id/service` | Add service |

### Query Parameters

#### Pagination
- `page`: Page number (default: 1)
- `limit`: Items per page (default: 10, max: 100)
- `sortBy`: Field to sort by
- `sortOrder`: Sort direction (`asc`, `desc`, `1`, `-1`)

#### Filtering
- `status`: Filter by status
- `type`: Filter by type
- `startDate`: Start date for date range
- `endDate`: End date for date range
- `q`: Search query

### Example Requests

#### Create a Guest
```http
POST /api/guests
Content-Type: application/json

{
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@example.com",
  "phone": "+1234567890",
  "type": "individual",
  "address": "123 Main St, New York, NY",
  "nationality": "American",
  "idNumber": "ID123456789",
  "dateOfBirth": "1990-05-15"
}
```

#### Create a Room
```http
POST /api/rooms
Content-Type: application/json

{
  "roomNumber": "101",
  "type": "single",
  "pricePerNight": 100,
  "capacity": 1,
  "amenities": ["WiFi", "TV", "Air Conditioning"],
  "description": "Comfortable single room",
  "floor": 1
}
```

#### Create a Booking
```http
POST /api/bookings
Content-Type: application/json

{
  "guestId": "60f7b3b3b3b3b3b3b3b3b3b3",
  "roomId": "60f7b3b3b3b3b3b3b3b3b3b4",
  "checkInDate": "2024-01-15",
  "checkOutDate": "2024-01-18",
  "numberOfGuests": 2,
  "specialRequests": "Late check-in requested"
}
```

## 🔧 Development

### Available Scripts

- `npm start`: Start production server
- `npm run dev`: Start development server with auto-restart
- `npm run seed`: Seed database with sample data
- `npm test`: Run tests (not implemented yet)

### Environment Variables

| Variable | Description | Default |
|----------|-------------|----------|
| `PORT` | Server port | 5000 |
| `NODE_ENV` | Environment | development |
| `MONGODB_URI` | MongoDB connection string | Required |
| `JWT_SECRET` | JWT secret key | Required |
| `JWT_EXPIRES_IN` | JWT expiration time | 24h |
| `CLIENT_URL` | Frontend URL for CORS | http://localhost:3000 |
| `RATE_LIMIT_WINDOW_MS` | Rate limit window | 900000 (15 min) |
| `RATE_LIMIT_MAX_REQUESTS` | Max requests per window | 100 |
| `BCRYPT_SALT_ROUNDS` | Bcrypt salt rounds | 12 |

## 🧪 Testing

You can test the API using:

1. **Postman**: Import the API endpoints and test manually
2. **curl**: Use command line to test endpoints
3. **Frontend Integration**: Connect with your Flutter mobile app

### Sample curl Commands

```bash
# Health check
curl http://localhost:5000/api/health

# Get all guests
curl http://localhost:5000/api/guests

# Get guest by ID
curl http://localhost:5000/api/guests/GUEST_ID

# Create a new guest
curl -X POST http://localhost:5000/api/guests \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Test",
    "lastName": "User",
    "email": "test@example.com",
    "phone": "+1234567890",
    "type": "individual"
  }'
```

## 🚀 Deployment

1. **Set production environment variables**
2. **Use a production MongoDB instance**
3. **Set `NODE_ENV=production`**
4. **Use a process manager like PM2**:
   ```bash
   npm install -g pm2
   pm2 start server.js --name hotel-api
   ```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📝 License

This project is licensed under the MIT License.

## 🆘 Support

If you encounter any issues or have questions, please create an issue in the repository.