import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../services/auth_service.dart';
import 'home_screen.dart';
import '../../create/create_screen.dart';
import '../../my_bids/my_bids_screen.dart';
import '../../listings/listings_screen.dart';
import '../../profile/settings_screen.dart';
import '../../admin/admin_dashboard_screen.dart';
import '../../seller_bids/seller_bids_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _TabItem {
  final Widget screen;
  final NavigationDestination destination;

  const _TabItem({required this.screen, required this.destination});
}

class _AppShellState extends State<AppShell> {
  int selectedIndex = 0;
  String? _role;
  bool _roleLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await AuthService().getCurrentUserRole();
    if (!mounted) return;
    setState(() {
      _role = role;
      _roleLoaded = true;
    });
  }

  //  bidder → Home, My Bids, Settings
  //  seller → Home, Create, Listings, Settings
  //  both   → Home, Create, Listings, My Bids, Settings   ← basic user
  //  admin  → Home, Admin, Settings
  List<_TabItem> get _tabs {
    final role = _role ?? 'both';
    final tabs = <_TabItem>[];

    tabs.add(
      const _TabItem(
        screen: HomeScreen(),
        destination: NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
      ),
    );

    if (role == 'seller' || role == 'both') {
      tabs.add(
        const _TabItem(
          screen: CreateScreen(),
          destination: NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Create',
          ),
        ),
      );
      tabs.add(
        const _TabItem(
          screen: ListingsScreen(),
          destination: NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Listings',
          ),
        ),
      );
    }

    if (role == 'bidder' || role == 'both') {
      tabs.add(
        const _TabItem(
          screen: MyBidsScreen(),
          destination: NavigationDestination(
            icon: Icon(Icons.gavel_outlined),
            label: 'My Bids',
          ),
        ),
      );
    }
    if (role == 'seller' || role == 'both') {
      tabs.add(
        const _TabItem(
          screen: SellerBidsScreen(),
          destination: NavigationDestination(
            icon: Icon(Icons.request_quote_outlined),
            label: 'Bids',
          ),
        ),
      );
    }

    if (role == 'admin') {
      tabs.add(
        const _TabItem(
          screen: AdminDashboardScreen(),
          destination: NavigationDestination(
            icon: Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
        ),
      );
    }

    tabs.add(
      const _TabItem(
        screen: ProfileScreen(),
        destination: NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Settings',
        ),
      ),
    );

    return tabs;
  }

  @override
  Widget build(BuildContext context) {
    if (!_roleLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final tabs = _tabs;
    final index = selectedIndex.clamp(0, tabs.length - 1).toInt();

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: tabs.map((t) => t.screen).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => selectedIndex = i),
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: AppTheme.gold.withValues(alpha: 0.2),
        destinations: tabs.map((t) => t.destination).toList(),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderScreen({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 55, color: AppTheme.gold),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'This section is coming soon.',
              style: TextStyle(color: AppTheme.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}
