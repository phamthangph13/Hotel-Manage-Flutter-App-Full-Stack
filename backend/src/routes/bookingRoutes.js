const express = require('express');
const { BookingController } = require('../controllers');
const {
  validateBooking,
  validateObjectId,
  validatePagination,
  validateDateRange,
  asyncHandler
} = require('../middleware');

const router = express.Router();

// GET /api/bookings - Lấy danh sách tất cả bookings với pagination và filtering
router.get('/', 
  validatePagination,
  asyncHandler(BookingController.getAllBookings)
);

// GET /api/bookings/stats - Lấy thống kê bookings
router.get('/stats', 
  asyncHandler(BookingController.getBookingStats)
);

// GET /api/bookings/date-range - Lấy bookings theo khoảng thời gian
router.get('/date-range', 
  validateDateRange,
  asyncHandler(BookingController.getBookingsByDateRange)
);

// GET /api/bookings/today/checkins - Lấy danh sách check-in hôm nay
router.get('/today/checkins', 
  asyncHandler(BookingController.getTodayCheckIns)
);

// GET /api/bookings/today/checkouts - Lấy danh sách check-out hôm nay
router.get('/today/checkouts', 
  asyncHandler(BookingController.getTodayCheckOuts)
);

// GET /api/bookings/check-availability - Kiểm tra tình trạng phòng
router.get('/check-availability', 
  asyncHandler(BookingController.checkRoomAvailability)
);

// GET /api/bookings/:id - Lấy thông tin booking theo ID
router.get('/:id', 
  validateObjectId,
  asyncHandler(BookingController.getBookingById)
);

// POST /api/bookings - Tạo booking mới
router.post('/', 
  validateBooking,
  asyncHandler(BookingController.createBooking)
);

// PUT /api/bookings/:id - Cập nhật thông tin booking
router.put('/:id', 
  validateObjectId,
  validateBooking,
  asyncHandler(BookingController.updateBooking)
);

// PATCH /api/bookings/:id/cancel - Hủy booking
router.patch('/:id/cancel', 
  validateObjectId,
  asyncHandler(BookingController.cancelBooking)
);

// PATCH /api/bookings/:id/checkin - Check-in guest
router.patch('/:id/checkin', 
  validateObjectId,
  asyncHandler(BookingController.checkInGuest)
);

// PATCH /api/bookings/:id/checkout - Check-out guest
router.patch('/:id/checkout', 
  validateObjectId,
  asyncHandler(BookingController.checkOutGuest)
);

// POST /api/bookings/:id/payment - Thêm thanh toán
router.post('/:id/payment', 
  validateObjectId,
  asyncHandler(BookingController.addPayment)
);

// POST /api/bookings/:id/service - Thêm dịch vụ
router.post('/:id/service', 
  validateObjectId,
  asyncHandler(BookingController.addService)
);

module.exports = router;