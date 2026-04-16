import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart'; // <--- N'oublie pas cet import !

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _currentIndex = 0;

  // C'EST ICI QUE TU METS LA LISTE :
  final List<Widget> _pages = [
    const DashboardScreen(),
    const Center(child: Text("Marché", style: TextStyle(color: Colors.white))), 
    const Center(child: Text("Portfolio", style: TextStyle(color: Colors.white))),
    const ProfileScreen(), // Ton nouvel écran de profil
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Le body utilise l'index pour afficher la bonne page de la liste
      body: _pages[_currentIndex],
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // Change l'index quand on clique
          });
        },
        backgroundColor: const Color(0xFF121212),
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Marché'),
          BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Wallet'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Profil'),
        ],
      ),
    );
  }
}