import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../config/app_theme.dart';
import '../../models/booking.dart';
import '../../models/guest.dart';
import '../../models/room.dart';
import '../../controllers/hotel_provider.dart';

class RecentBookingsWidget extends StatelessWidget {
  const RecentBookingsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HotelProvider>(
      builder: (context, hotelProvider, child) {
        final recentBookings = hotelProvider.bookings
            .where((booking) => booking.status == BookingStatus.confirmed)
            .take(5)
            .toList();

        if (recentBookings.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingL),
              child: Column(
                children: [
                  Icon(
                    Icons.book_outlined,
                    size: AppConstants.iconXL,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  ),
                  const SizedBox(height: AppConstants.spacingM),
                  Text(
                    'Chưa có đặt phòng nào',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacingM),
            child: Column(
              children: recentBookings
                  .map((booking) => _buildBookingItem(context, booking))
                  .toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBookingItem(BuildContext context, Booking booking) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getStatusColor(booking.status),
        child: Icon(
          _getStatusIcon(booking.status),
          color: Colors.white,
          size: AppConstants.iconM,
        ),
      ),
      title: Text(
        booking.guest?.fullName ?? 'Khách hàng',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phòng ${booking.room?.roomNumber ?? 'N/A'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            '${_formatDate(booking.checkInDate)} - ${_formatDate(booking.checkOutDate)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            booking.status.name.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: _getStatusColor(booking.status),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${NumberFormat.currency(locale: 'vi_VN', symbol: AppConstants.currencySymbol).format(booking.totalAmount)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      onTap: () {
        // TODO: Navigate to booking detail
      },
    );
  }

  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return AppTheme.warningColor;
      case BookingStatus.confirmed:
        return AppTheme.infoColor;
      case BookingStatus.checkedIn:
        return AppTheme.successColor;
      case BookingStatus.checkedOut:
        return AppTheme.textSecondary;
      case BookingStatus.cancelled:
        return AppTheme.errorColor;
      case BookingStatus.noShow:
        return AppTheme.errorColor;
    }
  }

  IconData _getStatusIcon(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Icons.schedule;
      case BookingStatus.confirmed:
        return Icons.check_circle;
      case BookingStatus.checkedIn:
        return Icons.login;
      case BookingStatus.checkedOut:
        return Icons.logout;
      case BookingStatus.cancelled:
        return Icons.cancel;
      case BookingStatus.noShow:
        return Icons.error;
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM').format(date);
  }
}