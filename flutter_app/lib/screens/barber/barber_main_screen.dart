import 'package:flutter/material.dart';
import '../../widgets/responsive_scaffold.dart';
import 'barber_dashboard_screen.dart';
import 'barber_schedule_screen.dart';
import 'order_detail_screen.dart';
import 'barber_wallet_screen.dart';
import 'barber_profile_screen.dart';

class BarberMainScreen extends StatefulWidget {
  const BarberMainScreen({super.key});

  @override
  State<BarberMainScreen> createState() => _BarberMainScreenState();
}

class _BarberMainScreenState extends State<BarberMainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    BarberDashboardScreen(),
    BarberScheduleScreen(),
    OrderDetailScreen(),
    BarberWalletScreen(),
    BarberProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      title: 'Blackstone Barber Partner',
      currentIndex: _currentIndex,
      onNavigationChanged: (index) {
        if (index < 0 || index >= _pages.length) return;
        setState(() {
          _currentIndex = index;
        });
      },
      navItems: [
        ResponsiveNavItem(icon: Icons.speed, label: 'Dash'),
        ResponsiveNavItem(icon: Icons.calendar_month, label: 'Jadwal'),
        ResponsiveNavItem(icon: Icons.content_cut, label: 'Job', isCenterAction: true),
        ResponsiveNavItem(icon: Icons.account_balance_wallet_outlined, label: 'Dompet'),
        ResponsiveNavItem(icon: Icons.person_outline, label: 'Profil'),
      ],
      body: IndexedStack(
        index: _currentIndex < _pages.length ? _currentIndex : 0,
        children: _pages,
      ),
    );
  }
}
