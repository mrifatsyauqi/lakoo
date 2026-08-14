import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Screen 22 "Merchant Bottom Navigation" (PROMPT_02 SS18, SS20): a
/// persistent Dashboard/Orders/Products/More shell around the four
/// dashboard branches. Only Dashboard and More are Phase-2-ready
/// destinations -- Orders/Products render as controlled placeholder shells
/// (PROMPT_02 SS20: "Do not implement future Commerce modules merely to
/// make navigation clickable").
class DashboardShell extends StatelessWidget {
  const DashboardShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), label: 'Orders'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined), label: 'Products'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}
