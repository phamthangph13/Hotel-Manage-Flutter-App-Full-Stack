import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../views/screens/home_screen.dart';
import '../views/screens/rooms/rooms_screen.dart';
import '../views/screens/rooms/room_detail_screen.dart';
import '../views/screens/rooms/add_room_screen.dart';
import '../views/screens/bookings/bookings_screen.dart';
import '../views/screens/bookings/booking_detail_screen.dart';
import '../views/screens/bookings/add_booking_screen.dart';
import '../views/screens/guests/guests_screen.dart';
import '../views/screens/guests/guest_detail_screen.dart';
import '../views/screens/guests/add_guest_screen.dart';
import '../views/screens/settings/settings_screen.dart';
import '../views/screens/profile/profile_screen.dart';
import '../views/screens/main_screen.dart';
import '../views/api_test_screen.dart';
import '../views/screens/guests/guest_management_screen.dart';
import '../views/screens/rooms/room_management_screen.dart';
import '../views/screens/bookings/booking_management_screen.dart';
import 'constants.dart';

class AppRouter {
  static final GoRouter _router = GoRouter(
    initialLocation: AppConstants.homeRoute,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return MainScreen(child: child);
        },
        routes: [
          GoRoute(
            path: AppConstants.homeRoute,
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppConstants.roomsRoute,
            name: 'rooms',
            builder: (context, state) => const RoomsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'add-room',
                builder: (context, state) => const AddRoomScreen(),
              ),
              GoRoute(
                path: ':id',
                name: 'room-detail',
                builder: (context, state) {
                  final roomId = state.pathParameters['id']!;
                  return RoomDetailScreen(roomId: roomId);
                },
              ),
            ],
          ),
          GoRoute(
            path: AppConstants.bookingsRoute,
            name: 'bookings',
            builder: (context, state) => const BookingsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'add-booking',
                builder: (context, state) => const AddBookingScreen(),
              ),
              GoRoute(
                path: ':id',
                name: 'booking-detail',
                builder: (context, state) {
                  final bookingId = state.pathParameters['id']!;
                  return BookingDetailScreen(bookingId: bookingId);
                },
              ),
            ],
          ),
          GoRoute(
            path: AppConstants.guestsRoute,
            name: 'guests',
            builder: (context, state) => const GuestsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                name: 'add-guest',
                builder: (context, state) => const AddGuestScreen(),
              ),
              GoRoute(
                path: ':id',
                name: 'guest-detail',
                builder: (context, state) {
                  final guestId = state.pathParameters['id']!;
                  return GuestDetailScreen(guestId: guestId);
                },
              ),
            ],
          ),
          GoRoute(
            path: AppConstants.settingsRoute,
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: AppConstants.profileRoute,
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: AppConstants.apiTestRoute,
            name: 'api-test',
            builder: (context, state) => const ApiTestScreen(),
          ),
          GoRoute(
            path: AppConstants.guestManagementRoute,
            name: 'guest-management',
            builder: (context, state) => const GuestManagementScreen(),
          ),
          GoRoute(
            path: AppConstants.roomManagementRoute,
            name: 'room-management',
            builder: (context, state) => const RoomManagementScreen(),
          ),
          GoRoute(
            path: AppConstants.bookingManagementRoute,
            name: 'booking-management',
            builder: (context, state) => const BookingManagementScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Trang không tồn tại',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Đường dẫn "${state.uri}" không được tìm thấy.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppConstants.homeRoute),
              child: const Text('Về trang chủ'),
            ),
          ],
        ),
      ),
    ),
  );

  static GoRouter get router => _router;
}