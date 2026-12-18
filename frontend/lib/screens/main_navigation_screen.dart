import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/design_system.dart';
import 'dashboard_screen.dart';
import 'workout_history_screen.dart';
import 'nutrition_screen.dart';
import 'progress_hub_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    if (index >= 0 && index < 5) {
      setState(() => _currentIndex = index);
    }
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  static const _navItems = [
    (label: "Home", icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    (label: "Workouts", icon: Icons.fitness_center_outlined, activeIcon: Icons.fitness_center_rounded),
    (label: "Nutrition", icon: Icons.restaurant_outlined, activeIcon: Icons.restaurant_rounded),
    (label: "Progress", icon: Icons.show_chart_rounded, activeIcon: Icons.insights_rounded),
    (label: "Profile", icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      DashboardScreen(onNavigate: _navigateToTab, onOpenDrawer: _openDrawer),
      WorkoutHistoryScreen(onOpenDrawer: _openDrawer),
      NutritionScreen(onOpenDrawer: _openDrawer),
      ProgressHubScreen(onOpenDrawer: _openDrawer),
      ProfileScreen(onOpenDrawer: _openDrawer),
    ];

    final isWide = MediaQuery.of(context).size.width >= 840;
    final bg = AppTheme.bg(context);
    final surface = AppTheme.card(context);
    final border = AppTheme.border(context);
    final ink = AppTheme.ink(context);
    final muted = AppTheme.inkMuted(context);

    if (isWide) {
      return Scaffold(
        key: _scaffoldKey,
        drawer: const LiftLogDrawer(),
        backgroundColor: bg,
        body: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: surface,
                border: Border(right: BorderSide(color: border)),
              ),
              child: NavigationRail(
                selectedIndex: _currentIndex,
                onDestinationSelected: _navigateToTab,
                backgroundColor: surface,
                extended: MediaQuery.of(context).size.width >= 1120,
                indicatorColor: AppTheme.primaryLime,
                selectedIconTheme: const IconThemeData(color: AppTheme.charcoal),
                unselectedIconTheme: IconThemeData(color: muted),
                selectedLabelTextStyle: TextStyle(color: ink, fontWeight: FontWeight.w700),
                unselectedLabelTextStyle: TextStyle(color: AppTheme.inkSecondary(context), fontWeight: FontWeight.w500),
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    children: [
                      const LiftLogLogo(size: 38),
                      const SizedBox(height: 10),
                      IconButton(
                        tooltip: "Menu (Library, Store, Tutorial)",
                        icon: Icon(Icons.menu_rounded, color: ink),
                        onPressed: _openDrawer,
                      ),
                    ],
                  ),
                ),
                destinations: _navItems
                    .map(
                      (item) => NavigationRailDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.activeIcon),
                        label: Text(item.label),
                      ),
                    )
                    .toList(),
              ),
            ),
            Expanded(
              child: IndexedStack(index: _currentIndex, children: screens),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: const LiftLogDrawer(),
      backgroundColor: bg,
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: surface,
          border: Border(top: BorderSide(color: border)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                color: selected ? ink : muted,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _navigateToTab,
            backgroundColor: surface,
            indicatorColor: AppTheme.primaryLime,
            surfaceTintColor: Colors.transparent,
            height: 64,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: _navItems
                .map(
                  (item) => NavigationDestination(
                    icon: Icon(item.icon, color: muted),
                    selectedIcon: Icon(item.activeIcon, color: AppTheme.charcoal),
                    label: item.label,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
