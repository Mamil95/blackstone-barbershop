import 'package:flutter/material.dart';
import '../../widgets/responsive_scaffold.dart';
import 'customer_home_screen.dart';
import 'ai_scanner_screen.dart';
import 'home_service_booking_screen.dart';
import 'customer_profile_screen.dart';

class CustomerMainScreen extends StatefulWidget {
  const CustomerMainScreen({super.key});

  @override
  State<CustomerMainScreen> createState() => _CustomerMainScreenState();
}

class _CustomerMainScreenState extends State<CustomerMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    CustomerHomeScreen(),
    HomeServiceBookingScreen(),
    AiScannerScreen(),
    CustomerProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'Blackstone Customer',
      currentIndex: _currentIndex,
      onNavigationChanged: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      navItems: const [
        ResponsiveNavItem(icon: Icons.home_outlined, label: 'Home'),
        ResponsiveNavItem(icon: Icons.calendar_today_outlined, label: 'Booking'),
        ResponsiveNavItem(icon: Icons.qr_code_scanner, label: 'AI Scan', isCenterAction: true),
        ResponsiveNavItem(icon: Icons.person_outline, label: 'Profile'),
      ],
      body: IndexedStack(
        index: _currentIndex < _pages.length ? _currentIndex : 0,
        children: _pages,
      ),
    );
  }
}