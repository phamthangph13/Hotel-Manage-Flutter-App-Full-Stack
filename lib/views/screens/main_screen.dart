import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/constants.dart';

class MainScreen extends StatefulWidget {
  final Widget child;

  const MainScreen({super.key, required this.child});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: AppStrings.home,
      route: AppConstants.homeRoute,
    ),
    NavigationItem(
      icon: Icons.hotel_outlined,
      selectedIcon: Icons.hotel,
      label: AppStrings.rooms,
      route: AppConstants.roomsRoute,
    ),
    NavigationItem(
      icon: Icons.book_outlined,
      selectedIcon: Icons.book,
      label: AppStrings.bookings,
      route: AppConstants.bookingsRoute,
    ),
    NavigationItem(
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
      label: AppStrings.guests,
      route: AppConstants.guestsRoute,
    ),
    NavigationItem(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: AppStrings.settings,
      route: AppConstants.settingsRoute,
    ),
  ];

  int _getCurrentIndex() {
    final String location = GoRouterState.of(context).uri.path;
    
    // Tìm index phù hợp nhất dựa trên route hiện tại
    for (int i = 0; i < _navigationItems.length; i++) {
      if (location == _navigationItems[i].route || 
          (location.startsWith(_navigationItems[i].route) && 
           _navigationItems[i].route != '/')) {
        return i;
      }
    }
    return 0;
  }

  void _onItemTapped(int index) {
    context.go(_navigationItems[index].route);
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex();
    
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: _onItemTapped,
        items: _navigationItems.map((item) {
          final isSelected = _navigationItems.indexOf(item) == currentIndex;
          return BottomNavigationBarItem(
            icon: Icon(isSelected ? item.selectedIcon : item.icon),
            label: item.label,
          );
        }).toList(),
      ),
    );
  }
}

class NavigationItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;

  NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });
}