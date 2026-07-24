import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/settings_service.dart';
import 'dashboard_screen.dart';
import 'calendar_screen.dart';
import 'events_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _screens = const [
    DashboardScreen(),
    CalendarScreen(),
    EventsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final isAr = settings.language == 'ar';

    final labels = isAr
        ? ['الرئيسية', 'التقويم', 'المناسبات', 'الإعدادات']
        : ['Accueil', 'Calendrier', 'Événements', 'Paramètres'];

    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard_rounded),
            label: labels[0],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.calendar_month_rounded),
            label: labels[1],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.event_rounded),
            label: labels[2],
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_rounded),
            label: labels[3],
          ),
        ],
      ),
    );
  }
}
