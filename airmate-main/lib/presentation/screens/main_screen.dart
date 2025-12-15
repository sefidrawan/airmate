import 'package:flutter/material.dart';

// Screens
import 'dashboard_screen.dart';
import 'knowledge_screen.dart';
import 'emergency_screen.dart';
import 'diary_screen.dart';
import 'profile_screen.dart';

// Widgets & Services
import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';
import '../widgets/ad_banner_widget.dart'; // <--- WICHTIG: Import

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      DashboardScreen(onTabChange: (index) => _onItemTapped(index)),
      const KnowledgeScreen(),
      const EmergencyScreen(),
      const DiaryScreen(),
      const ProfileScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
      valueListenable: ThemeService().paletteNotifier,
      builder: (context, colors, child) {
        return Scaffold(
          backgroundColor: colors.background,

          // HIER IST DIE MAGIE:
          body: Column(
            children: [
              // Der Inhalt (Dashboard, Profil etc.) nimmt den ganzen Platz
              Expanded(
                child: _screens[_selectedIndex],
              ),

              // Der Banner sitzt fix ganz unten (über der Navigation)
              // Er bleibt stehen, auch wenn du den Tab wechselst.
              const AdBannerWidget(),
            ],
          ),

          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onItemTapped,
            backgroundColor: colors.surface,
            indicatorColor: colors.primary.withOpacity(0.2),
            elevation: 2,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined, color: _selectedIndex == 0 ? colors.primary : colors.textSecondary),
                selectedIcon: Icon(Icons.dashboard, color: colors.primary),
                label: 'Start',
              ),
              NavigationDestination(
                icon: Icon(Icons.school_outlined, color: _selectedIndex == 1 ? colors.primary : colors.textSecondary),
                selectedIcon: Icon(Icons.school, color: colors.primary),
                label: 'Wissen',
              ),
              NavigationDestination(
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: colors.statusDanger.withOpacity(0.1), shape: BoxShape.circle),
                  child: Icon(Icons.emergency_outlined, color: colors.statusDanger),
                ),
                selectedIcon: Icon(Icons.emergency, color: colors.statusDanger),
                label: 'Notfall',
              ),
              NavigationDestination(
                icon: Icon(Icons.book_outlined, color: _selectedIndex == 3 ? colors.primary : colors.textSecondary),
                selectedIcon: Icon(Icons.book, color: colors.primary),
                label: 'Tagebuch',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline, color: _selectedIndex == 4 ? colors.primary : colors.textSecondary),
                selectedIcon: Icon(Icons.person, color: colors.primary),
                label: 'Profil',
              ),
            ],
          ),
        );
      },
    );
  }
}