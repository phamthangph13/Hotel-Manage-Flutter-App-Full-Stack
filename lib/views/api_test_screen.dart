import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/hotel_provider.dart';
import '../models/guest.dart';
import '../models/room.dart';
import '../models/booking.dart';

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _apiHealthy = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _checkApiHealth();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkApiHealth() async {
    final provider = Provider.of<HotelProvider>(context, listen: false);
    final healthy = await provider.checkApiHealth();
    setState(() {
      _apiHealthy = healthy;
    });
    
    if (healthy) {
      // Load initial data
      provider.loadGuests();
      provider.loadRooms();
      provider.loadBookings();
      provider.loadStatistics();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Test & Integration'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Status', icon: Icon(Icons.health_and_safety)),
            Tab(text: 'Guests', icon: Icon(Icons.people)),
            Tab(text: 'Rooms', icon: Icon(Icons.hotel)),
            Tab(text: 'Bookings', icon: Icon(Icons.book_online)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStatusTab(),
          _buildGuestsTab(),
          _buildRoomsTab(),
          _buildBookingsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _refreshData,
        backgroundColor: Colors.blue[600],
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }

  Widget _buildStatusTab() {
    return Consumer<HotelProvider>(builder: (context, provider, child) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _apiHealthy ? Icons.check_circle : Icons.error,
                          color: _apiHealthy ? Colors.green : Colors.red,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'API Status: ${_apiHealthy ? 'Connected' : 'Disconnected'}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Backend URL: http://localhost:5000/api',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (provider.errorMessage != null)
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red),
                          const SizedBox(width: 8),
                          Text(
                            'Error',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: Colors.red),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        provider.errorMessage!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: provider.clearError,
                        child: const Text('Clear Error'),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (provider.statistics.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Statistics',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      _buildStatisticRow(
                        'Total Guests',
                        provider.statistics['guests']?['total']?.toString() ?? '0',
                        Icons.people,
                      ),
                      _buildStatisticRow(
                        'Total Rooms',
                        provider.statistics['rooms']?['total']?.toString() ?? '0',
                        Icons.hotel,
                      ),
                      _buildStatisticRow(
                        'Total Bookings',
                        provider.statistics['bookings']?['total']?.toString() ?? '0',
                        Icons.book_online,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildStatisticRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue[600]),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildGuestsTab() {
    return Consumer<HotelProvider>(builder: (context, provider, child) {
      if (provider.isGuestsLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (provider.guests.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No guests found', style: TextStyle(fontSize: 18)),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.guests.length,
        itemBuilder: (context, index) {
          final guest = provider.guests[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue[600],
                child: Text(
                  guest.firstName[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(guest.fullName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(guest.email),
                  Text('Type: ${guest.type.displayName}'),
                ],
              ),
              trailing: Chip(
                label: Text(guest.type.displayName),
                backgroundColor: _getGuestTypeColor(guest.type),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildRoomsTab() {
    return Consumer<HotelProvider>(builder: (context, provider, child) {
      if (provider.isRoomsLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (provider.rooms.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.hotel_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No rooms found', style: TextStyle(fontSize: 18)),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.rooms.length,
        itemBuilder: (context, index) {
          final room = provider.rooms[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getRoomStatusColor(room.status),
                child: Text(
                  room.roomNumber,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
              title: Text('Room ${room.roomNumber}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Type: ${room.type.displayName}'),
                  Text('Floor: ${room.floor} | Capacity: ${room.capacity}'),
                  Text('\$${room.pricePerNight}/night'),
                ],
              ),
              trailing: Chip(
                label: Text(room.status.displayName),
                backgroundColor: _getRoomStatusColor(room.status),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildBookingsTab() {
    return Consumer<HotelProvider>(builder: (context, provider, child) {
      if (provider.isBookingsLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (provider.bookings.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.book_online_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No bookings found', style: TextStyle(fontSize: 18)),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.bookings.length,
        itemBuilder: (context, index) {
          final booking = provider.bookings[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: _getBookingStatusColor(booking.status),
                child: const Icon(Icons.book, color: Colors.white),
              ),
              title: Text('Booking #${booking.id.substring(0, 8)}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (booking.guest != null)
                    Text('Guest: ${booking.guest!.fullName}'),
                  if (booking.room != null)
                    Text('Room: ${booking.room!.roomNumber}'),
                  Text('Check-in: ${_formatDate(booking.checkInDate)}'),
                  Text('Total: \$${booking.totalAmount}'),
                ],
              ),
              trailing: Chip(
                label: Text(booking.status.displayName),
                backgroundColor: _getBookingStatusColor(booking.status),
              ),
            ),
          );
        },
      );
    });
  }

  Color _getGuestTypeColor(GuestType type) {
    switch (type) {
      case GuestType.individual:
        return Colors.blue[100]!;
      case GuestType.business:
        return Colors.blue[100]!;
      case GuestType.group:
        return Colors.amber[100]!;
    }
  }

  Color _getRoomStatusColor(RoomStatus status) {
    switch (status) {
      case RoomStatus.available:
        return Colors.green;
      case RoomStatus.occupied:
        return Colors.red;
      case RoomStatus.maintenance:
        return Colors.orange;
      case RoomStatus.cleaning:
        return Colors.blue;
      case RoomStatus.reserved:
        return Colors.purple;
    }
  }

  Color _getBookingStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Colors.orange;
      case BookingStatus.confirmed:
        return Colors.blue;
      case BookingStatus.checkedIn:
        return Colors.green;
      case BookingStatus.checkedOut:
        return Colors.grey;
      case BookingStatus.cancelled:
        return Colors.red;
      case BookingStatus.noShow:
        return Colors.red[300]!;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _refreshData() async {
    final provider = Provider.of<HotelProvider>(context, listen: false);
    await provider.refreshAll();
  }
}