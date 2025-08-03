import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../config/constants.dart';
import '../../../config/app_theme.dart';
import '../../../models/booking.dart';
import '../../../controllers/hotel_provider.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/booking_filter_bottom_sheet.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final TextEditingController _searchController = TextEditingController();
  BookingStatus? _selectedStatus;
  PaymentStatus? _selectedPaymentStatus;
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    // Use Future.microtask to ensure the widget is fully built
    Future.microtask(() => _loadBookings());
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
        title: const Text(AppStrings.bookings),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: Consumer<HotelProvider>(
        builder: (context, provider, child) {
          // Use provider bookings directly instead of local state
          final bookings = provider.bookings;
          final filteredBookings = _getFilteredBookings(bookings);
          
          return Column(
            children: [
              _buildSearchBar(),
              _buildFilterChips(),
              Expanded(
                child: provider.isBookingsLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredBookings.isEmpty
                        ? _buildEmptyState()
                        : _buildBookingsListDirect(filteredBookings),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNewBooking,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Tìm kiếm theo tên khách hoặc số phòng...',
          prefixIcon: Icon(Icons.search),
        ),
        onChanged: _filterBookings,
      ),
    );
  }

  Widget _buildFilterChips() {
    final hasFilters = _selectedStatus != null ||
        _selectedPaymentStatus != null ||
        _selectedDateRange != null;

    if (!hasFilters) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingM),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (_selectedStatus != null)
            Padding(
              padding: const EdgeInsets.only(right: AppConstants.spacingS),
              child: FilterChip(
                label: Text(_selectedStatus!.displayName),
                selected: true,
                onSelected: (_) {
                  setState(() {
                    _selectedStatus = null;
                  });
                  _filterBookings(_searchController.text);
                },
                deleteIcon: const Icon(Icons.close, size: 18),
                onDeleted: () {
                  setState(() {
                    _selectedStatus = null;
                  });
                  _filterBookings(_searchController.text);
                },
              ),
            ),
          if (_selectedPaymentStatus != null)
            Padding(
              padding: const EdgeInsets.only(right: AppConstants.spacingS),
              child: FilterChip(
                label: Text(_selectedPaymentStatus!.displayName),
                selected: true,
                onSelected: (_) {
                  setState(() {
                    _selectedPaymentStatus = null;
                  });
                  _filterBookings(_searchController.text);
                },
                deleteIcon: const Icon(Icons.close, size: 18),
                onDeleted: () {
                  setState(() {
                    _selectedPaymentStatus = null;
                  });
                  _filterBookings(_searchController.text);
                },
              ),
            ),
          if (_selectedDateRange != null)
            Padding(
              padding: const EdgeInsets.only(right: AppConstants.spacingS),
              child: FilterChip(
                label: Text(
                  '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}',
                ),
                selected: true,
                onSelected: (_) {
                  setState(() {
                    _selectedDateRange = null;
                  });
                  _filterBookings(_searchController.text);
                },
                deleteIcon: const Icon(Icons.close, size: 18),
                onDeleted: () {
                  setState(() {
                    _selectedDateRange = null;
                  });
                  _filterBookings(_searchController.text);
                },
              ),
            ),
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
            Icons.event_busy,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.spacingL),
          Text(
            'Không có đặt phòng nào',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.spacingM),
          Text(
            'Hãy tạo đặt phòng mới để bắt đầu',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: AppConstants.spacingL),
          ElevatedButton(
            onPressed: _addNewBooking,
            child: const Text('Tạo đặt phòng mới'),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsListDirect(List<Booking> bookings) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.spacingM),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppConstants.spacingM),
          child: BookingCard(
            booking: booking,
            onTap: () => _viewBookingDetail(booking.id),
          ),
        );
      },
    );
  }

  void _filterBookings(String query) {
    // Don't call setState here as it's called during build
    // The filtering will be done automatically in the build method
  }

  List<Booking> _getFilteredBookings(List<Booking> bookings) {
    List<Booking> filtered = bookings;
    final query = _searchController.text;

    // Apply search filter
    if (query.isNotEmpty) {
      filtered = filtered.where((booking) {
        final matchesSearch = booking.guest?.firstName.toLowerCase().contains(query.toLowerCase()) == true ||
            booking.guest?.lastName.toLowerCase().contains(query.toLowerCase()) == true ||
            booking.room?.roomNumber.toLowerCase().contains(query.toLowerCase()) == true;
        return matchesSearch;
      }).toList();
    }

    // Apply status filters
    if (_selectedStatus != null) {
      filtered = filtered.where((booking) => booking.status == _selectedStatus).toList();
    }
    if (_selectedPaymentStatus != null) {
      filtered = filtered.where((booking) => booking.paymentStatus == _selectedPaymentStatus).toList();
    }
    if (_selectedDateRange != null) {
      filtered = filtered.where((booking) {
        return booking.checkInDate.isAfter(_selectedDateRange!.start.subtract(const Duration(days: 1))) &&
               booking.checkInDate.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    return filtered;
  }

  Future<void> _loadBookings() async {
    try {
      final hotelProvider = Provider.of<HotelProvider>(context, listen: false);
      await hotelProvider.loadBookings();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppConstants.networkError),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => BookingFilterBottomSheet(
        selectedStatus: _selectedStatus,
        selectedPaymentStatus: _selectedPaymentStatus,
        selectedDateRange: _selectedDateRange,
        onApplyFilters: (status, paymentStatus, dateRange) {
          setState(() {
            _selectedStatus = status;
            _selectedPaymentStatus = paymentStatus;
            _selectedDateRange = dateRange;
          });
          _filterBookings(_searchController.text);
        },
      ),
    );
  }

  void _addNewBooking() async {
    final result = await context.push('/bookings/add');
    // Consumer will automatically update the UI when provider changes
  }

  void _viewBookingDetail(String bookingId) {
    context.push('/bookings/$bookingId');
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  List<Booking> _getMockBookings() {
    return [
      Booking(
        id: '1',
        guestId: 'guest1',
        roomId: 'room1',
        checkInDate: DateTime.now(),
        checkOutDate: DateTime.now().add(const Duration(days: 2)),
        numberOfGuests: 2,
        totalAmount: 1600000,
        paidAmount: 800000,
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.partial,
        specialRequests: 'Phòng tầng cao, view đẹp',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now(),
        services: [],
      ),
      Booking(
        id: '2',
        guestId: 'guest2',
        roomId: 'room2',
        checkInDate: DateTime.now().add(const Duration(days: 1)),
        checkOutDate: DateTime.now().add(const Duration(days: 3)),
        numberOfGuests: 1,
        totalAmount: 1200000,
        paidAmount: 1200000,
        status: BookingStatus.checkedIn,
        paymentStatus: PaymentStatus.paid,
        specialRequests: '',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        updatedAt: DateTime.now(),
        services: [],
      ),
      Booking(
        id: '3',
        guestId: 'guest3',
        roomId: 'room3',
        checkInDate: DateTime.now().subtract(const Duration(days: 1)),
        checkOutDate: DateTime.now().add(const Duration(days: 1)),
        numberOfGuests: 4,
        totalAmount: 2400000,
        paidAmount: 0,
        status: BookingStatus.pending,
        paymentStatus: PaymentStatus.pending,
        specialRequests: 'Cần thêm giường phụ',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now(),
        services: [],
      ),
    ];
  }
}