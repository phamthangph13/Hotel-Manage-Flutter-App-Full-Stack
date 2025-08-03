import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../config/app_theme.dart';
import '../../../models/guest.dart';
import '../../../services/guest_service.dart';
import 'guest_form_screen.dart';

class GuestDetailScreen extends StatefulWidget {
  final String guestId;

  const GuestDetailScreen({
    super.key,
    required this.guestId,
  });

  @override
  State<GuestDetailScreen> createState() => _GuestDetailScreenState();
}

class _GuestDetailScreenState extends State<GuestDetailScreen> {
  Guest? guest;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadGuest();
  }

  Future<void> _loadGuest() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      final guestData = await GuestService.getGuestById(widget.guestId);
      
      if (mounted) {
        setState(() {
          guest = guestData;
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
        title: Text('Chi tiết khách hàng'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              if (guest != null) {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GuestFormScreen(guest: guest),
                  ),
                );
                if (result == true) {
                  _loadGuest(); // Reload guest data after edit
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
                        onPressed: _loadGuest,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                )
              : guest != null
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.all(AppConstants.spacingM),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildGuestHeader(),
                          const SizedBox(height: AppConstants.spacingL),
                          _buildPersonalInfo(),
                          const SizedBox(height: AppConstants.spacingL),
                          _buildContactInfo(),
                          const SizedBox(height: AppConstants.spacingL),
                          _buildAccountInfo(),
                        ],
                      ),
                    )
                  : const Center(
                      child: Text('Không tìm thấy thông tin khách hàng'),
                    ),
    );
  }

  Widget _buildGuestHeader() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: _getTypeColor(guest!.type),
              child: Text(
                _getInitials(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guest!.fullName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppConstants.spacingXS),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingS,
                      vertical: AppConstants.spacingXS,
                    ),
                    decoration: BoxDecoration(
                      color: _getTypeColor(guest!.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusS),
                    ),
                    child: Text(
                      guest!.type.displayName,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: _getTypeColor(guest!.type),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin cá nhân',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            _buildInfoRow('Họ', guest!.firstName),
            _buildInfoRow('Tên', guest!.lastName),
            _buildInfoRow('Ngày sinh', guest!.dateOfBirth != null ? _formatDate(guest!.dateOfBirth!) : 'N/A'),
            _buildInfoRow('Quốc tịch', guest!.nationality ?? 'N/A'),
            _buildInfoRow('CMND/CCCD', guest!.idNumber ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin liên hệ',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            _buildInfoRow('Email', guest!.email),
            _buildInfoRow('Số điện thoại', guest!.phone),
            _buildInfoRow('Địa chỉ', guest!.address ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin tài khoản',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppConstants.spacingM),
            _buildInfoRow('Ngày tạo', _formatDate(guest!.createdAt)),
            _buildInfoRow('Cập nhật lần cuối', _formatDate(guest!.updatedAt)),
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

  String _getInitials() {
    final firstInitial = guest!.firstName.isNotEmpty ? guest!.firstName[0] : '';
    final lastInitial = guest!.lastName.isNotEmpty ? guest!.lastName[0] : '';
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}