import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../config/constants.dart';
import '../../../config/app_theme.dart';
import '../../../models/room.dart';
import '../../../controllers/hotel_provider.dart';
import '../../widgets/room_card.dart';
import '../../widgets/room_filter_bottom_sheet.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Room> _rooms = [];
  List<Room> _filteredRooms = [];
  bool _isLoading = true;
  RoomStatus? _selectedStatus;
  RoomType? _selectedType;
  int? _selectedFloor;

  @override
  void initState() {
    super.initState();
    _loadRooms();
    _searchController.addListener(_filterRooms);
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
        title: const Text(AppStrings.rooms),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addNewRoom,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          Expanded(
            child: _buildRoomsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm theo số phòng...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final hasFilters = _selectedStatus != null || 
                      _selectedType != null || 
                      _selectedFloor != null;
    
    if (!hasFilters) return const SizedBox.shrink();

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingM),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (_selectedStatus != null)
            _buildFilterChip(
              label: _selectedStatus!.displayName,
              onDeleted: () {
                setState(() {
                  _selectedStatus = null;
                });
                _filterRooms();
              },
            ),
          if (_selectedType != null)
            _buildFilterChip(
              label: _selectedType!.displayName,
              onDeleted: () {
                setState(() {
                  _selectedType = null;
                });
                _filterRooms();
              },
            ),
          if (_selectedFloor != null)
            _buildFilterChip(
              label: 'Tầng $_selectedFloor',
              onDeleted: () {
                setState(() {
                  _selectedFloor = null;
                });
                _filterRooms();
              },
            ),
          const SizedBox(width: AppConstants.spacingS),
          ActionChip(
            label: const Text('Xóa tất cả'),
            onPressed: () {
              setState(() {
                _selectedStatus = null;
                _selectedType = null;
                _selectedFloor = null;
              });
              _filterRooms();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required VoidCallback onDeleted,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppConstants.spacingS),
      child: Chip(
        label: Text(label),
        onDeleted: onDeleted,
        deleteIcon: const Icon(Icons.close, size: 18),
      ),
    );
  }

  Widget _buildRoomsList() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_filteredRooms.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.hotel_outlined,
              size: AppConstants.iconXL * 2,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: AppConstants.spacingL),
            Text(
              _rooms.isEmpty ? 'Chưa có phòng nào' : 'Không tìm thấy phòng phù hợp',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            if (_rooms.isEmpty)
              ElevatedButton.icon(
                onPressed: _addNewRoom,
                icon: const Icon(Icons.add),
                label: const Text('Thêm phòng đầu tiên'),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadRooms,
      child: GridView.builder(
        padding: const EdgeInsets.all(AppConstants.spacingM),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: AppConstants.spacingM,
          mainAxisSpacing: AppConstants.spacingM,
        ),
        itemCount: _filteredRooms.length,
        itemBuilder: (context, index) {
          final room = _filteredRooms[index];
          return RoomCard(
            room: room,
            onTap: () => _navigateToRoomDetail(room.id),
          );
        },
      ),
    );
  }

  void _filterRooms() {
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredRooms = _rooms.where((room) {
        final matchesSearch = room.roomNumber.toLowerCase().contains(query);
        final matchesStatus = _selectedStatus == null || room.status == _selectedStatus;
        final matchesType = _selectedType == null || room.type == _selectedType;
        final matchesFloor = _selectedFloor == null || room.floor == _selectedFloor;
        
        return matchesSearch && matchesStatus && matchesType && matchesFloor;
      }).toList();
    });
  }

  Future<void> _loadRooms() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final hotelProvider = Provider.of<HotelProvider>(context, listen: false);
      await hotelProvider.loadRooms();
      _rooms = hotelProvider.rooms;
      _filterRooms();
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

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => RoomFilterBottomSheet(
        selectedStatus: _selectedStatus,
        selectedType: _selectedType,
        selectedFloor: _selectedFloor,
        onApplyFilters: (status, type, floor) {
          setState(() {
            _selectedStatus = status;
            _selectedType = type;
            _selectedFloor = floor;
          });
          _filterRooms();
        },
      ),
    );
  }

  void _addNewRoom() async {
    final result = await context.push('/rooms/add');
    if (result == true) {
      _loadRooms();
    }
  }

  void _navigateToRoomDetail(String roomId) {
    context.go('/rooms/$roomId');
  }

  List<Room> _getMockRooms() {
    return List.generate(20, (index) {
      final roomNumber = '${(index ~/ 10 + 1)}${(index % 10 + 1).toString().padLeft(2, '0')}';
      final types = RoomType.values;
      final statuses = RoomStatus.values;
      
      return Room(
        id: 'room_$index',
        roomNumber: roomNumber,
        type: types[index % types.length],
        status: statuses[index % statuses.length],
        pricePerNight: (500000 + (index * 50000)).toDouble(),
        capacity: 2 + (index % 3),
        amenities: ['WiFi', 'TV', 'Điều hòa'],
        description: 'Phòng $roomNumber với đầy đủ tiện nghi hiện đại',
        images: [],
        floor: (index ~/ 10) + 1,
      );
    });
  }
}