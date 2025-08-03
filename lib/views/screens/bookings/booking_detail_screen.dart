import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../config/app_theme.dart';
import '../../../models/booking.dart';
import '../../../services/booking_service.dart';
import 'booking_form_screen.dart';

class BookingDetailScreen extends StatefulWidget {
  final String bookingId;

  const BookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  Booking? booking;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadBooking();
  }

  Future<void> _loadBooking() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      final bookingData = await BookingService.getBookingById(widget.bookingId);
      
      if (mounted) {
        setState(() {
          booking = bookingData;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết đặt phòng #${widget.bookingId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              if (booking != null) {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookingFormScreen(booking: booking),
                  ),
                );
                if (result == true) {
                  _loadBooking(); // Reload booking data after edit
                }
              }
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppTheme.errorColor,
                      ),
                      const SizedBox(height: AppConstants.spacingM),
                      Text(
                        'Có lỗi xảy ra',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppConstants.spacingS),
                      Text(
                        error!,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppConstants.spacingM),
                      ElevatedButton(
                        onPressed: _loadBooking,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                )
              : booking != null
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(AppConstants.spacingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildBookingInfo(),
                          const SizedBox(height: AppConstants.spacingL),
                          _buildGuestInfo(),
                          const SizedBox(height: AppConstants.spacingL),
                          _buildRoomInfo(),
                          const SizedBox(height: AppConstants.spacingL),
                          _buildPaymentInfo(),
                        ],
                      ),
                    )
                  : const Center(
                      child: Text('Không tìm thấy thông tin đặt phòng'),
                    ),
    );
  }

  Widget _buildBookingInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin đặt phòng',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            _buildInfoRow('Mã đặt phòng', booking!.id),
            _buildInfoRow('Trạng thái', booking!.status.displayName),
            _buildInfoRow('Ngày tạo', _formatDate(booking!.createdAt)),
            _buildInfoRow('Cập nhật lần cuối', _formatDate(booking!.updatedAt)),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin khách hàng',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            _buildInfoRow('Tên khách hàng', booking!.guest?.fullName ?? 'N/A'),
            _buildInfoRow('Số lượng khách', '${booking!.numberOfGuests} người'),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin phòng',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            _buildInfoRow('Số phòng', booking!.room?.roomNumber ?? 'N/A'),
            _buildInfoRow('Ngày nhận phòng', _formatDate(booking!.checkInDate)),
            _buildInfoRow('Ngày trả phòng', _formatDate(booking!.checkOutDate)),
            _buildInfoRow('Số đêm', '${booking!.checkOutDate.difference(booking!.checkInDate).inDays} đêm'),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin thanh toán',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            _buildInfoRow('Tổng tiền', _formatCurrency(booking!.totalAmount)),
            _buildInfoRow('Trạng thái thanh toán', booking!.paymentStatus.displayName),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )} VNĐ';
  }
}