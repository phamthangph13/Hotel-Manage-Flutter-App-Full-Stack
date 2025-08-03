import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../config/app_theme.dart';
import '../../models/guest.dart';

class GuestCard extends StatelessWidget {
  final Guest guest;
  final VoidCallback? onTap;

  const GuestCard({
    super.key,
    required this.guest,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: AppConstants.spacingM),
              _buildContactInfo(context),
              const SizedBox(height: AppConstants.spacingM),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _getTypeColor(guest.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusL),
          ),
          child: Center(
            child: Text(
              _getInitials(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _getTypeColor(guest.type),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${guest.firstName} ${guest.lastName}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppConstants.spacingXS),
              Row(
                children: [
                  Icon(
                    _getTypeIcon(guest.type),
                    size: AppConstants.iconS,
                    color: _getTypeColor(guest.type),
                  ),
                  const SizedBox(width: AppConstants.spacingXS),
                  Text(
                    guest.type.displayName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _getTypeColor(guest.type),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingS,
          ),
          decoration: BoxDecoration(
            color: _getTypeColor(guest.type),
            borderRadius: BorderRadius.circular(AppConstants.radiusS),
          ),
          child: Text(
            guest.nationality ?? 'N/A',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo(BuildContext context) {
    return Column(
      children: [
        _buildContactRow(
          context,
          Icons.email_outlined,
          guest.email,
        ),
        const SizedBox(height: AppConstants.spacingS),
        _buildContactRow(
          context,
          Icons.phone_outlined,
          guest.phone,
        ),
        if (guest.address != null && guest.address!.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spacingS),
          _buildContactRow(
            context,
            Icons.location_on_outlined,
            guest.address!,
            maxLines: 2,
          ),
        ],
      ],
    );
  }

  Widget _buildContactRow(
    BuildContext context,
    IconData icon,
    String text, {
    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: AppConstants.iconS,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: AppConstants.spacingM),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ngày sinh',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXS),
              Text(
                guest.dateOfBirth != null ? _formatDate(guest.dateOfBirth!) : 'N/A',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CMND/CCCD',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXS),
              Text(
                guest.idNumber ?? 'N/A',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tham gia',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXS),
              Text(
                _formatDate(guest.createdAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getInitials() {
    final firstInitial = guest.firstName.isNotEmpty ? guest.firstName[0] : '';
    final lastInitial = guest.lastName.isNotEmpty ? guest.lastName[0] : '';
    return '$firstInitial$lastInitial'.toUpperCase();
  }

  Color _getTypeColor(GuestType type) {
    switch (type) {
      case GuestType.individual:
        return AppTheme.primaryColor;
      case GuestType.business:
        return AppTheme.infoColor;
      case GuestType.group:
        return AppTheme.warningColor;
    }
  }

  IconData _getTypeIcon(GuestType type) {
    switch (type) {
      case GuestType.individual:
        return Icons.person;
      case GuestType.business:
        return Icons.business;
      case GuestType.group:
        return Icons.group;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}