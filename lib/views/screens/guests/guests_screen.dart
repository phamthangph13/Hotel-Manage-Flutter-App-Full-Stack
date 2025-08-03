import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../config/constants.dart';
import '../../../config/app_theme.dart';
import '../../../models/guest.dart';
import '../../../controllers/hotel_provider.dart';
import '../../widgets/guest_card.dart';

class GuestsScreen extends StatefulWidget {
  const GuestsScreen({super.key});

  @override
  State<GuestsScreen> createState() => _GuestsScreenState();
}

class _GuestsScreenState extends State<GuestsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Guest> _guests = [];
  List<Guest> _filteredGuests = [];
  bool _isLoading = true;
  GuestType? _selectedType;

  @override
  void initState() {
    super.initState();
    _loadGuests();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.guests),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredGuests.isEmpty
                    ? _buildEmptyState()
                    : _buildGuestsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewGuest,
        child: const Icon(Icons.person_add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Tìm kiếm theo tên, email hoặc số điện thoại...',
          prefixIcon: Icon(Icons.search),
        ),
        onChanged: _filterGuests,
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingM),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          FilterChip(
            label: const Text('Tất cả'),
            selected: _selectedType == null,
            onSelected: (selected) {
              setState(() {
                _selectedType = null;
              });
              _filterGuests(_searchController.text);
            },
          ),
          const SizedBox(width: AppConstants.spacingS),
          ...GuestType.values.map((type) {
            return Padding(
              padding: const EdgeInsets.only(right: AppConstants.spacingS),
              child: FilterChip(
                label: Text(type.displayName),
                selected: _selectedType == type,
                onSelected: (selected) {
                  setState(() {
                    _selectedType = selected ? type : null;
                  });
                  _filterGuests(_searchController.text);
                },
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            'Không có khách hàng nào',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            'Hãy thêm khách hàng mới để bắt đầu',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          ElevatedButton(
            onPressed: _addNewGuest,
            child: const Text('Thêm khách hàng mới'),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      itemCount: _filteredGuests.length,
      itemBuilder: (context, index) {
        final guest = _filteredGuests[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
          child: GuestCard(
            guest: guest,
            onTap: () => _viewGuestDetail(guest.id),
          ),
        );
      },
    );
  }

  void _filterGuests(String query) {
    setState(() {
      _filteredGuests = _guests.where((guest) {
        final matchesSearch = query.isEmpty ||
            guest.firstName.toLowerCase().contains(query.toLowerCase()) ||
            guest.lastName.toLowerCase().contains(query.toLowerCase()) ||
            guest.email.toLowerCase().contains(query.toLowerCase()) ||
            guest.phone.contains(query);

        final matchesType = _selectedType == null || guest.type == _selectedType;

        return matchesSearch && matchesType;
      }).toList();
    });
  }

  Future<void> _loadGuests() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final hotelProvider = Provider.of<HotelProvider>(context, listen: false);
      await hotelProvider.loadGuests();
      _guests = hotelProvider.guests;
      _filteredGuests = _guests;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppConstants.networkError),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sắp xếp theo',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingL),
            ListTile(
              leading: const Icon(Icons.sort_by_alpha),
              title: const Text('Tên A-Z'),
              onTap: () {
                _sortGuests((a, b) => a.firstName.compareTo(b.firstName));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort_by_alpha),
              title: const Text('Tên Z-A'),
              onTap: () {
                _sortGuests((a, b) => b.firstName.compareTo(a.firstName));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Mới nhất'),
              onTap: () {
                _sortGuests((a, b) => b.createdAt.compareTo(a.createdAt));
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Cũ nhất'),
              onTap: () {
                _sortGuests((a, b) => a.createdAt.compareTo(b.createdAt));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _sortGuests(int Function(Guest, Guest) compare) {
    setState(() {
      _filteredGuests.sort(compare);
      _guests.sort(compare);
    });
  }

  void _addNewGuest() async {
    final result = await context.push('/guests/add');
    if (result == true) {
      _loadGuests();
    }
  }

  void _viewGuestDetail(String guestId) {
    context.push('/guests/$guestId');
  }

  List<Guest> _getMockGuests() {
    return [
      Guest(
        id: '1',
        firstName: 'Nguyễn',
        lastName: 'Văn An',
        email: 'nguyenvanan@email.com',
        phone: '0901234567',
        address: '123 Đường ABC, Quận 1, TP.HCM',
        nationality: 'Việt Nam',
        idNumber: '123456789',
        dateOfBirth: DateTime(1990, 5, 15),
        type: GuestType.individual,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now(),
      ),
      Guest(
        id: '2',
        firstName: 'Trần',
        lastName: 'Thị Bình',
        email: 'tranthibinh@email.com',
        phone: '0912345678',
        address: '456 Đường XYZ, Quận 3, TP.HCM',
        nationality: 'Việt Nam',
        idNumber: '987654321',
        dateOfBirth: DateTime(1985, 8, 20),
        type: GuestType.business,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now(),
      ),
      Guest(
        id: '3',
        firstName: 'John',
        lastName: 'Smith',
        email: 'johnsmith@email.com',
        phone: '+1234567890',
        address: '789 Main St, New York, USA',
        nationality: 'USA',
        idNumber: 'P123456789',
        dateOfBirth: DateTime(1988, 12, 10),
        type: GuestType.group,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now(),
      ),
      Guest(
        id: '4',
        firstName: 'Lê',
        lastName: 'Minh Cường',
        email: 'leminhcuong@email.com',
        phone: '0923456789',
        address: '321 Đường DEF, Quận 7, TP.HCM',
        nationality: 'Việt Nam',
        idNumber: '456789123',
        dateOfBirth: DateTime(1992, 3, 25),
        type: GuestType.individual,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}