import 'package:flutter/material.dart';
import '../models/prayer.dart';
import '../screens/home_screen.dart';
import '../screens/all_prayers_screen.dart';
import '../screens/qibla_screen.dart';
import '../screens/settings_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int index = 0;
  List<Prayer> prayers = [];

  void updatePrayers(List<Prayer> p) {
    setState(() => prayers = p);
  }

  void goToPrayersTab() {
    setState(() => index = 1);
  }
  void goToQiblaTab() {
    setState(() => index = 2); 
  }
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onPrayersLoaded: updatePrayers,
        onGoToPrayers: goToPrayersTab,
        onGoToQibla: goToQiblaTab,
      ),
      AllPrayersScreen(prayers: prayers),
      const QiblaScreen(),
      const SettingsScreen(),

    ];

    return Scaffold(
      body: SafeArea(child: pages[index]),

      bottomNavigationBar: BottomNavigationBar(
        // 🔒 boutons fixes et compacts
        type: BottomNavigationBarType.fixed,

        currentIndex: index,
        onTap: (i) => setState(() => index = i),

        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,

        iconSize: 22,              
        selectedFontSize: 11,      
        unselectedFontSize: 11,

        showSelectedLabels: true,
        showUnselectedLabels: true,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: "Prières",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: "Qibla",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: "Paramètres",
          ),
        ],
      ),
    );
  }
}
