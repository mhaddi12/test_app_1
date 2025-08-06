import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:test_app_1/core/constraint/widgets/bottom_navigation.dart';
import 'package:test_app_1/core/views/current_orders_screen.dart';
import 'package:test_app_1/core/views/on_hold_orders_screen.dart';
import 'package:test_app_1/core/views/cancelled_orders_screen.dart';
import 'package:test_app_1/core/views/profile_screen.dart';

class MainPage extends StatefulWidget {
  const MainPage({Key? key}) : super(key: key);

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
 
    const CurrentOrdersScreen(),
    const OnHoldOrdersScreen(),
    const CancelledOrdersScreen(),
    const ProfileScreen(),
  ];

  final List<String> _screenTitles = [
    'Current Orders',
    'On-Hold Orders', 
    'Cancelled Orders',
    'Profile',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _screenTitles[_currentIndex],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.indigo,
        elevation: 2,
        centerTitle: true,
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
