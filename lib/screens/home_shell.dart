import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/language_controller.dart';

import 'accessibility_settings_page.dart';
import 'applications_page.dart';
import 'job_search_page.dart';
import 'profile_page.dart';
import 'saved_jobs_page.dart';

/// Kerangka utama aplikasi. Memakai NavigationBar di layar sempit
/// dan NavigationRail di layar lebar seperti web atau tablet.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const double _wideLayoutBreakpoint = 840;

  static const List<_Destination> _destinations = [
    _Destination(
      idLabel: 'Cari Kerja',
      enLabel: 'Find Jobs',
      icon: Icons.search,
      selectedIcon: Icons.manage_search,
    ),
    _Destination(
      idLabel: 'Tersimpan',
      enLabel: 'Saved',
      icon: Icons.bookmark_border,
      selectedIcon: Icons.bookmark,
    ),
    _Destination(
      idLabel: 'Lamaran',
      enLabel: 'Applications',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
    ),
    _Destination(
      idLabel: 'Profil',
      enLabel: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
    _Destination(
      idLabel: 'Pengaturan',
      enLabel: 'Settings',
      icon: Icons.tune,
      selectedIcon: Icons.tune,
    ),
  ];

  static const List<Widget> _pages = [
    JobSearchPage(),
    SavedJobsPage(),
    ApplicationsPage(),
    ProfilePage(),
    AccessibilitySettingsPage(),
  ];

  int _selectedIndex = 0;

  void _selectDestination(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= _wideLayoutBreakpoint;
    final language =
        context.watch<LanguageController?>()?.language ??
        AppLanguage.indonesian;
    final pages = IndexedStack(index: _selectedIndex, children: _pages);

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: _selectDestination,
              destinations: [
                for (final destination in _destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    selectedIcon: Icon(destination.selectedIcon),
                    label: Text(destination.label(language)),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pages),
          ],
        ),
      );
    }

    return Scaffold(
      body: pages,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectDestination,
        destinations: [
          for (final destination in _destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label(language),
            ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.idLabel,
    required this.enLabel,
    required this.icon,
    required this.selectedIcon,
  });

  final String idLabel;
  final String enLabel;
  final IconData icon;
  final IconData selectedIcon;

  String label(AppLanguage language) =>
      language == AppLanguage.english ? enLabel : idLabel;
}
