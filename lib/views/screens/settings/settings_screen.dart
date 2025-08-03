import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../config/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _autoBackup = true;
  String _selectedLanguage = 'Tiếng Việt';
  String _selectedCurrency = 'VND';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        children: [
          _buildSection(
            'Giao diện',
            [
              _buildSwitchTile(
                'Chế độ tối',
                'Sử dụng giao diện tối',
                Icons.dark_mode,
                _isDarkMode,
                (value) {
                  setState(() {
                    _isDarkMode = value;
                  });
                  _showFeatureNotAvailable();
                },
              ),
              _buildDropdownTile(
                'Ngôn ngữ',
                'Chọn ngôn ngữ hiển thị',
                Icons.language,
                _selectedLanguage,
                ['Tiếng Việt', 'English'],
                (value) {
                  setState(() {
                    _selectedLanguage = value!;
                  });
                  _showFeatureNotAvailable();
                },
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          _buildSection(
            'Thông báo',
            [
              _buildSwitchTile(
                'Bật thông báo',
                'Nhận thông báo về đặt phòng mới',
                Icons.notifications,
                _notificationsEnabled,
                (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                  _showFeatureNotAvailable();
                },
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          _buildSection(
            'Dữ liệu',
            [
              _buildSwitchTile(
                'Sao lưu tự động',
                'Tự động sao lưu dữ liệu hàng ngày',
                Icons.backup,
                _autoBackup,
                (value) {
                  setState(() {
                    _autoBackup = value;
                  });
                  _showFeatureNotAvailable();
                },
              ),
              _buildActionTile(
                'Xuất dữ liệu',
                'Xuất dữ liệu ra file Excel',
                Icons.file_download,
                () => _showFeatureNotAvailable(),
              ),
              _buildActionTile(
                'Nhập dữ liệu',
                'Nhập dữ liệu từ file Excel',
                Icons.file_upload,
                () => _showFeatureNotAvailable(),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          _buildSection(
            'Hệ thống',
            [
              _buildDropdownTile(
                'Đơn vị tiền tệ',
                'Chọn đơn vị tiền tệ hiển thị',
                Icons.attach_money,
                _selectedCurrency,
                ['VND', 'USD', 'EUR'],
                (value) {
                  setState(() {
                    _selectedCurrency = value!;
                  });
                  _showFeatureNotAvailable();
                },
              ),
              _buildActionTile(
                'Quản lý người dùng',
                'Thêm, sửa, xóa tài khoản người dùng',
                Icons.people,
                () => _showFeatureNotAvailable(),
              ),
              _buildActionTile(
                'Cấu hình khách sạn',
                'Thông tin cơ bản về khách sạn',
                Icons.hotel,
                () => _showFeatureNotAvailable(),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingL),
          _buildSection(
            'Hỗ trợ',
            [
              _buildActionTile(
                'Hướng dẫn sử dụng',
                'Xem hướng dẫn chi tiết',
                Icons.help,
                () => _showFeatureNotAvailable(),
              ),
              _buildActionTile(
                'Liên hệ hỗ trợ',
                'Gửi phản hồi hoặc báo lỗi',
                Icons.support_agent,
                () => _showFeatureNotAvailable(),
              ),
              _buildActionTile(
                'Thông tin ứng dụng',
                'Phiên bản ${AppConstants.appVersion}',
                Icons.info,
                () => _showAppInfo(),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXL),
          _buildDangerSection(),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppConstants.spacingM,
            bottom: AppConstants.spacingM,
          ),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
        ),
        Card(
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: DropdownButton<String>(
        value: value,
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
        underline: const SizedBox(),
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildDangerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppConstants.spacingM,
            bottom: AppConstants.spacingM,
          ),
          child: Text(
            'Vùng nguy hiểm',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.errorColor,
            ),
          ),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.delete_forever, color: AppTheme.errorColor),
                title: const Text('Xóa tất cả dữ liệu'),
                subtitle: const Text('Xóa vĩnh viễn tất cả dữ liệu trong ứng dụng'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showDeleteAllDataDialog,
              ),
              ListTile(
                leading: const Icon(Icons.restore, color: AppTheme.warningColor),
                title: const Text('Khôi phục cài đặt gốc'),
                subtitle: const Text('Đặt lại tất cả cài đặt về mặc định'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showResetSettingsDialog,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showFeatureNotAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tính năng này sẽ được phát triển trong phiên bản tiếp theo'),
        backgroundColor: AppTheme.infoColor,
      ),
    );
  }

  void _showAppInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thông tin ứng dụng'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tên ứng dụng: ${AppConstants.appName}'),
            const SizedBox(height: AppConstants.spacingS),
            Text('Phiên bản: ${AppConstants.appVersion}'),
            const SizedBox(height: AppConstants.spacingS),
            const Text('Phát triển bởi: Hotel Management Team'),
            const SizedBox(height: AppConstants.spacingS),
            const Text('© 2024 Tất cả quyền được bảo lưu'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa dữ liệu'),
        content: const Text(
          'Bạn có chắc chắn muốn xóa tất cả dữ liệu? Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showFeatureNotAvailable();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.errorColor,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _showResetSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Khôi phục cài đặt'),
        content: const Text(
          'Bạn có muốn đặt lại tất cả cài đặt về mặc định không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _resetSettings();
            },
            child: const Text('Khôi phục'),
          ),
        ],
      ),
    );
  }

  void _resetSettings() {
    setState(() {
      _isDarkMode = false;
      _notificationsEnabled = true;
      _autoBackup = true;
      _selectedLanguage = 'Tiếng Việt';
      _selectedCurrency = 'VND';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã khôi phục cài đặt về mặc định'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }
}