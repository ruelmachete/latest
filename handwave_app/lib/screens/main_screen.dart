import 'package:flutter/material.dart';
import 'package:handwave_app/screens/home_screen.dart';
import 'package:handwave_app/screens/camera_screen.dart';
import 'package:handwave_app/screens/learn_screen.dart';
import 'package:handwave_app/screens/profile_screen.dart';
// --- 1. ADD THIS IMPORT ---
import 'package:handwave_app/screens/dictionary_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      HomeScreen(
        onNavigateToCamera: () => _onItemTapped(1),
        onNavigateToProfile: () => _onItemTapped(3),
        onNavigateToLearn: () => _onItemTapped(2),
        // --- 2. ADD THE NEW CALLBACK IMPLEMENTATION ---
        onNavigateToDictionary: () {
          // The Dictionary screen is not a main tab, so we PUSH it as a new page.
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const DictionaryScreen(),
            ),
          );
        },
      ),
      CameraScreen(), // Index 1
      const LearnScreen(), // Index 2
      const ProfileScreen(), // Index 3
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _widgetOptions,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt_outlined), label: 'Camera'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Learn'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey[600],
      ),
    );
  }
}
