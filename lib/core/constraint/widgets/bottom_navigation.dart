import 'package:flutter/material.dart';

class BottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      items: const [
      
        BottomNavigationBarItem(
          icon: Icon(Icons.delivery_dining),
          label: 'Current Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.pause_circle_outline),
          label: 'On Hold',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.cancel),
          label: 'Cancelled',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
