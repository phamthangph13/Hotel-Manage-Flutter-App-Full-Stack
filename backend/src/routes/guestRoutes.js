const express = require('express');
const { GuestController } = require('../controllers');
const {
  validateGuest,
  validateObjectId,
  validatePagination,
  asyncHandler
} = require('../middleware');

const router = express.Router();

// GET /api/guests - Lấy danh sách tất cả guests với pagination và filtering
router.get('/', 
  validatePagination,
  asyncHandler(GuestController.getAllGuests)
);

// GET /api/guests/stats - Lấy thống kê guests
router.get('/stats', 
  asyncHandler(GuestController.getGuestStats)
);

// GET /api/guests/search - Tìm kiếm guests
router.get('/search', 
  validatePagination,
  asyncHandler(GuestController.searchGuests)
);

// GET /api/guests/type/:type - Lấy guests theo loại
router.get('/type/:type', 
  validatePagination,
  asyncHandler(GuestController.getGuestsByType)
);

// GET /api/guests/check-email - Kiểm tra email đã tồn tại
router.get('/check-email', 
  asyncHandler(GuestController.checkEmailExists)
);

// GET /api/guests/:id - Lấy thông tin guest theo ID
router.get('/:id', 
  validateObjectId,
  asyncHandler(GuestController.getGuestById)
);

// POST /api/guests - Tạo guest mới
router.post('/', 
  validateGuest,
  asyncHandler(GuestController.createGuest)
);

// PUT /api/guests/:id - Cập nhật thông tin guest
router.put('/:id', 
  validateObjectId,
  validateGuest,
  asyncHandler(GuestController.updateGuest)
);

// DELETE /api/guests/:id - Xóa guest (soft delete)
router.delete('/:id', 
  validateObjectId,
  asyncHandler(GuestController.deleteGuest)
);

module.exports = router;