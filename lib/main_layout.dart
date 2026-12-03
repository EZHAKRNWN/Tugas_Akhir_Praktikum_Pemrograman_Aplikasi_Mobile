import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/repair_screen.dart';
import 'screens/tools_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  static const List<Widget> _layar = [
    DashboardScreen(),
    RepairScreen(),
    ToolsScreen(),
    ProfileScreen(),
  ];

  int _indexTerpilih = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _indexTerpilih, children: _layar),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indexTerpilih,
        onDestinationSelected: (index) {
          setState(() => _indexTerpilih = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dasbor'),
          NavigationDestination(icon: Icon(Icons.build), label: 'Perbaikan'),
          NavigationDestination(icon: Icon(Icons.handyman), label: 'Alat'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
