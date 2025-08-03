class AppConstants {
  // App Info
  static const String appName = 'Hotel Manager';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  static const String baseUrl = 'https://api.hotelmanager.com';
  static const String apiVersion = 'v1';
  static const Duration requestTimeout = Duration(seconds: 30);
  
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int maxNameLength = 50;
  static const int maxDescriptionLength = 500;
  
  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  
  // Currency
  static const String defaultCurrency = 'VND';
  static const String currencySymbol = '₫';
  
  // Room Configuration
  static const int maxRoomCapacity = 10;
  static const int minRoomCapacity = 1;
  static const double minRoomPrice = 0;
  static const double maxRoomPrice = 10000000;
  
  // Booking Configuration
  static const int maxBookingDays = 365;
  static const int minBookingDays = 1;
  static const int maxGuestsPerBooking = 20;
  
  // Image Configuration
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'webp'];
  static const int maxImagesPerRoom = 10;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  
  // Border Radius
  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 12.0;
  static const double radiusXL = 16.0;
  
  // Icon Sizes
  static const double iconS = 16.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
  
  // Error Messages
  static const String networkError = 'Lỗi kết nối mạng. Vui lòng thử lại.';
  static const String serverError = 'Lỗi máy chủ. Vui lòng thử lại sau.';
  static const String unknownError = 'Đã xảy ra lỗi không xác định.';
  static const String validationError = 'Dữ liệu không hợp lệ.';
  
  // Success Messages
  static const String saveSuccess = 'Lưu thành công!';
  static const String deleteSuccess = 'Xóa thành công!';
  static const String updateSuccess = 'Cập nhật thành công!';
  static const String createSuccess = 'Tạo mới thành công!';
  
  // Navigation Routes
  static const String homeRoute = '/';
  static const String loginRoute = '/login';
  static const String roomsRoute = '/rooms';
  static const String roomDetailRoute = '/rooms/:id';
  static const String bookingsRoute = '/bookings';
  static const String bookingDetailRoute = '/bookings/:id';
  static const String guestsRoute = '/guests';
  static const String guestDetailRoute = '/guests/:id';
  static const String settingsRoute = '/settings';
  static const String profileRoute = '/profile';
  static const String apiTestRoute = '/api-test';
  
  // Management routes
  static const String guestManagementRoute = '/guest-management';
  static const String roomManagementRoute = '/room-management';
  static const String bookingManagementRoute = '/booking-management';
  
  // Feature Flags
  static const bool enableDarkMode = true;
  static const bool enableNotifications = true;
  static const bool enableAnalytics = false;
  static const bool enableCrashReporting = false;
}

class AppStrings {
  // Common
  static const String ok = 'OK';
  static const String cancel = 'Hủy';
  static const String save = 'Lưu';
  static const String delete = 'Xóa';
  static const String edit = 'Sửa';
  static const String add = 'Thêm';
  static const String search = 'Tìm kiếm';
  static const String filter = 'Lọc';
  static const String sort = 'Sắp xếp';
  static const String refresh = 'Làm mới';
  static const String loading = 'Đang tải...';
  static const String noData = 'Không có dữ liệu';
  static const String retry = 'Thử lại';
  
  // Navigation
  static const String home = 'Trang chủ';
  static const String rooms = 'Phòng';
  static const String bookings = 'Đặt phòng';
  static const String guests = 'Khách hàng';
  static const String settings = 'Cài đặt';
  static const String profile = 'Hồ sơ';
  
  // Room
  static const String roomNumber = 'Số phòng';
  static const String roomType = 'Loại phòng';
  static const String roomStatus = 'Trạng thái';
  static const String roomPrice = 'Giá phòng';
  static const String roomCapacity = 'Sức chứa';
  static const String roomAmenities = 'Tiện nghi';
  static const String roomDescription = 'Mô tả';
  static const String roomImages = 'Hình ảnh';
  static const String roomFloor = 'Tầng';
  
  // Booking
  static const String checkIn = 'Nhận phòng';
  static const String checkOut = 'Trả phòng';
  static const String numberOfGuests = 'Số khách';
  static const String totalAmount = 'Tổng tiền';
  static const String paidAmount = 'Đã thanh toán';
  static const String remainingAmount = 'Còn lại';
  static const String bookingStatus = 'Trạng thái đặt phòng';
  static const String paymentStatus = 'Trạng thái thanh toán';
  static const String specialRequests = 'Yêu cầu đặc biệt';
  
  // Guest
  static const String firstName = 'Tên';
  static const String lastName = 'Họ';
  static const String fullName = 'Họ và tên';
  static const String email = 'Email';
  static const String phone = 'Số điện thoại';
  static const String address = 'Địa chỉ';
  static const String nationality = 'Quốc tịch';
  static const String idNumber = 'Số CMND/CCCD';
  static const String dateOfBirth = 'Ngày sinh';
  static const String guestType = 'Loại khách hàng';
}