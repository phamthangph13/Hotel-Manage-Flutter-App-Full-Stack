const express = require('express');
const { RoomController } = require('../controllers');
const {
  validateRoom,
  validateObjectId,
  validatePagination,
  validateDateRange,
  asyncHandler
} = require('../middleware');

const router = express.Router();

// GET /api/rooms - Lấy danh sách tất cả rooms với pagination và filtering
router.get('/', 
  validatePagination,
  asyncHandler(RoomController.getAllRooms)
);

// GET /api/rooms/stats - Lấy thống kê rooms
router.get('/stats', 
  asyncHandler(RoomController.getRoomStats)
);

// GET /api/rooms/available - Lấy danh sách rooms có sẵn
router.get('/available', 
  validatePagination,
  validateDateRange,
  asyncHandler(RoomController.getAvailableRooms)
);

// GET /api/rooms/type/:type - Lấy rooms theo loại
router.get('/type/:type', 
  validatePagination,
  asyncHandler(RoomController.getRoomsByType)
);

// GET /api/rooms/floor/:floor - Lấy rooms theo tầng
router.get('/floor/:floor', 
  validatePagination,
  asyncHandler(RoomController.getRoomsByFloor)
);

// GET /api/rooms/check-number - Kiểm tra số phòng đã tồn tại
router.get('/check-number', 
  asyncHandler(RoomController.checkRoomNumberExists)
);

// GET /api/rooms/:id - Lấy thông tin room theo ID
router.get('/:id', 
  validateObjectId,
  asyncHandler(RoomController.getRoomById)
);

// POST /api/rooms - Tạo room mới
router.post('/', 
  validateRoom,
  asyncHandler(RoomController.createRoom)
);

// PUT /api/rooms/:id - Cập nhật thông tin room
router.put('/:id', 
  validateObjectId,
  validateRoom,
  asyncHandler(RoomController.updateRoom)
);

// PATCH /api/rooms/:id/status - Cập nhật trạng thái room
router.patch('/:id/status', 
  validateObjectId,
  asyncHandler(RoomController.updateRoomStatus)
);

// PATCH /api/rooms/:id/cleaned - Đánh dấu room đã được dọn dẹp
router.patch('/:id/cleaned', 
  validateObjectId,
  asyncHandler(RoomController.markRoomCleaned)
);

// PATCH /api/rooms/:id/maintenance - Đánh dấu room cần bảo trì
router.patch('/:id/maintenance', 
  validateObjectId,
  asyncHandler(RoomController.markRoomForMaintenance)
);

// DELETE /api/rooms/:id - Xóa room (soft delete)
router.delete('/:id', 
  validateObjectId,
  asyncHandler(RoomController.deleteRoom)
);

module.exports = router;