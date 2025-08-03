import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/hotel_provider.dart';
import '../../../models/guest.dart';
import '../../../config/constants.dart';
import 'guest_form_screen.dart';

class GuestManagementScreen extends StatefulWidget {
  const GuestManagementScreen({super.key});

  @override
  State<GuestManagementScreen> createState() => _GuestManagementScreenState();
}

class _GuestManagementScreenState extends State<GuestManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  GuestType? _selectedType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HotelProvider>(context, listen: false).loadGuests();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Guest> _getFilteredGuests(List<Guest> guests) {
    return guests.where((guest) {
      final matchesSearch = _searchQuery.isEmpty ||
          guest.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          guest.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          guest.phone.contains(_searchQuery);
      
      final matchesType = _selectedType == null || guest.type == _selectedType;
      
      return matchesSearch && matchesType;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý khách hàng'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<HotelProvider>(context, listen: false).loadGuests();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm theo tên, email hoặc số điện thoại...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                // Filter by Type
                Row(
                  children: [
                    const Text('Loại khách hàng: ', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<GuestType?>(
                        value: _selectedType,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem<GuestType?>(
                            value: null,
                            child: Text('Tất cả'),
                          ),
                          ...GuestType.values.map((type) => DropdownMenuItem(
                            value: type,
                            child: Text(type.displayName),
                          )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Guests List
          Expanded(
            child: Consumer<HotelProvider>(builder: (context, provider, child) {
              if (provider.isGuestsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.error != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi: ${provider.error}',
                        style: const TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => provider.loadGuests(),
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                );
              }

              final filteredGuests = _getFilteredGuests(provider.guests);

              if (filteredGuests.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isNotEmpty || _selectedType != null
                            ? 'Không tìm thấy khách hàng phù hợp'
                            : 'Chưa có khách hàng nào',
                        style: const TextStyle(fontSize: 18),
                      ),
                      if (_searchQuery.isEmpty && _selectedType == null) ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Nhấn nút + để thêm khách hàng mới',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => provider.loadGuests(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredGuests.length,
                  itemBuilder: (context, index) {
                    final guest = filteredGuests[index];
                    return _buildGuestCard(guest, provider);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToGuestForm(),
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildGuestCard(Guest guest, HotelProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getTypeColor(guest.type),
                  radius: 24,
                  child: Text(
                    guest.firstName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guest.fullName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getTypeColor(guest.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _getTypeColor(guest.type).withOpacity(0.3)),
                        ),
                        child: Text(
                          guest.type.displayName,
                          style: TextStyle(
                            color: _getTypeColor(guest.type),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleMenuAction(value, guest, provider),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Chỉnh sửa'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Xóa', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.email, guest.email),
            const SizedBox(height: 8),
            _buildInfoRow(Icons.phone, guest.phone),
            if (guest.address?.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              _buildInfoRow(Icons.location_on, guest.address!),
            ],
            if (guest.nationality?.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              _buildInfoRow(Icons.flag, guest.nationality!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.grey[700]),
          ),
        ),
      ],
    );
  }

  Color _getTypeColor(GuestType type) {
    switch (type) {
      case GuestType.business:
          return Colors.blue[700]!;
        case GuestType.group:
          return Colors.orange[700]!;
      case GuestType.individual:
        return Colors.green[700]!;
    }
  }

  void _handleMenuAction(String action, Guest guest, HotelProvider provider) {
    switch (action) {
      case 'edit':
        _navigateToGuestForm(guest: guest);
        break;
      case 'delete':
        _showDeleteConfirmation(guest, provider);
        break;
    }
  }

  void _navigateToGuestForm({Guest? guest}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GuestFormScreen(guest: guest),
      ),
    ).then((_) {
      // Refresh the list when returning from form
      Provider.of<HotelProvider>(context, listen: false).loadGuests();
    });
  }

  void _showDeleteConfirmation(Guest guest, HotelProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa khách hàng "${guest.fullName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await provider.deleteGuest(guest.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Đã xóa khách hàng thành công'
                          : 'Lỗi khi xóa khách hàng',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}