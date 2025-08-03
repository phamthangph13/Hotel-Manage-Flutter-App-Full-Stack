import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/constants.dart';
import '../../config/app_theme.dart';
import '../../controllers/hotel_provider.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/recent_bookings_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final hotelProvider = Provider.of<HotelProvider>(context, listen: false);
    await Future.wait([
      hotelProvider.loadGuests(),
      hotelProvider.loadRooms(),
      hotelProvider.loadBookings(),
      hotelProvider.loadStatistics(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(),
              const SizedBox(height: AppConstants.spacingL),
              _buildDashboardCards(),
              const SizedBox(height: AppConstants.spacingL),
              _buildQuickActions(),
              const SizedBox(height: AppConstants.spacingL),
              _buildRecentBookings(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chào mừng đến với ${AppConstants.appName}',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingS),
            Text(
              'Hôm nay là ${_formatDate(DateTime.now())}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCards() {
    return Consumer<HotelProvider>(
      builder: (context, provider, child) {
        final totalRooms = provider.rooms.length;
        final availableRooms = provider.rooms.where((room) => room.status.name == 'available').length;
        final todayBookings = provider.bookings.where((booking) => 
          booking.createdAt.day == DateTime.now().day &&
          booking.createdAt.month == DateTime.now().month &&
          booking.createdAt.year == DateTime.now().year
        ).length;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tổng quan',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.spacingM),
            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              Row(
                children: [
                  Expanded(
                    child: DashboardCard(
                      title: 'Tổng phòng',
                      value: totalRooms.toString(),
                      icon: Icons.hotel,
                      color: AppTheme.primaryColor,
                      onTap: () => context.go(AppConstants.roomsRoute),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingM),
                  Expanded(
                    child: DashboardCard(
                      title: 'Phòng trống',
                      value: availableRooms.toString(),
                      icon: Icons.check_circle,
                      color: AppTheme.successColor,
                      onTap: () => context.go(AppConstants.roomsRoute),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingM),
              Row(
                children: [
                  Expanded(
                    child: DashboardCard(
                      title: 'Đặt phòng hôm nay',
                      value: todayBookings.toString(),
                      icon: Icons.calendar_today,
                      color: AppTheme.infoColor,
                      onTap: () => context.go(AppConstants.bookingManagementRoute),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingM),
                  Expanded(
                    child: DashboardCard(
                      title: 'Tổng khách hàng',
                      value: provider.guests.length.toString(),
                      icon: Icons.people,
                      color: AppTheme.warningColor,
                      onTap: () => context.go(AppConstants.guestManagementRoute),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quản lý',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.spacingM),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Quản lý Khách',
                icon: Icons.people,
                color: AppTheme.primaryColor,
                onTap: () => context.go(AppConstants.guestManagementRoute),
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: QuickActionCard(
                title: 'Quản lý Phòng',
                icon: Icons.hotel,
                color: AppTheme.successColor,
                onTap: () => context.go(AppConstants.roomManagementRoute),
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: QuickActionCard(
                title: 'Quản lý Đặt phòng',
                icon: Icons.book,
                color: AppTheme.infoColor,
                onTap: () => context.go(AppConstants.bookingManagementRoute),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingM),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                title: 'Đặt phòng mới',
                icon: Icons.add_circle,
                color: AppTheme.infoColor,
                onTap: () {
                  context.go('${AppConstants.bookingManagementRoute}/add');
                },
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: QuickActionCard(
                title: 'Kiểm tra API',
                icon: Icons.api,
                color: AppTheme.errorColor,
                onTap: () {
                  context.go(AppConstants.apiTestRoute);
                },
              ),
            ),
            const SizedBox(width: AppConstants.spacingM),
            Expanded(
              child: Container(), // Empty space for alignment
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentBookings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Đặt phòng gần đây',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => context.go(AppConstants.bookingsRoute),
              child: const Text('Xem tất cả'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingM),
        const RecentBookingsWidget(),
      ],
    );
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
      'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }
}