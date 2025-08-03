import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/constants.dart';
import '../../config/app_theme.dart';
import '../../models/room.dart';

class RoomCard extends StatelessWidget {
  final Room room;
  final VoidCallback? onTap;

  const RoomCard({
    super.key,
    required this.room,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRoomNumber(context),
                    const SizedBox(height: AppConstants.spacingS),
                    _buildRoomType(context),
                    const SizedBox(height: AppConstants.spacingS),
                    _buildCapacity(context),
                    const Spacer(),
                    _buildPrice(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: _getStatusColor(room.status).withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppConstants.radiusL),
          topRight: Radius.circular(AppConstants.radiusL),
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              _getStatusIcon(room.status),
              size: AppConstants.iconL,
              color: _getStatusColor(room.status),
            ),
          ),
          Positioned(
            top: AppConstants.spacingS,
            right: AppConstants.spacingS,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingS,
                vertical: AppConstants.spacingXS,
              ),
              decoration: BoxDecoration(
                color: _getStatusColor(room.status),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Text(
                room.status.displayName,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: AppConstants.spacingS,
            left: AppConstants.spacingS,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingS,
                vertical: AppConstants.spacingXS,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(AppConstants.radiusS),
              ),
              child: Text(
                'Tầng ${room.floor}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomNumber(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.door_front_door,
          size: AppConstants.iconS,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: AppConstants.spacingXS),
        Text(
          'Phòng ${room.roomNumber}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildRoomType(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.category,
          size: AppConstants.iconS,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: AppConstants.spacingXS),
        Text(
          room.type.displayName,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildCapacity(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.people,
          size: AppConstants.iconS,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: AppConstants.spacingXS),
        Text(
          '${room.capacity} khách',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildPrice(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingS,
        vertical: AppConstants.spacingXS,
      ),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusS),
      ),
      child: Text(
        '${NumberFormat.currency(locale: 'vi_VN', symbol: AppConstants.currencySymbol).format(room.pricePerNight)}/đêm',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppTheme.primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getStatusColor(RoomStatus status) {
    switch (status) {
      case RoomStatus.available:
        return AppTheme.successColor;
      case RoomStatus.occupied:
        return AppTheme.primaryColor;
      case RoomStatus.maintenance:
        return AppTheme.errorColor;
      case RoomStatus.cleaning:
        return AppTheme.warningColor;
      case RoomStatus.reserved:
        return AppTheme.infoColor;
    }
  }

  IconData _getStatusIcon(RoomStatus status) {
    switch (status) {
      case RoomStatus.available:
        return Icons.check_circle;
      case RoomStatus.occupied:
        return Icons.person;
      case RoomStatus.maintenance:
        return Icons.build;
      case RoomStatus.cleaning:
        return Icons.cleaning_services;
      case RoomStatus.reserved:
        return Icons.event_seat;
    }
  }
}