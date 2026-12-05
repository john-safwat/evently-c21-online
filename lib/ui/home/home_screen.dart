import 'package:evently_c21_online/core/extensions/context_extension.dart';
import 'package:evently_c21_online/core/routes/app_routes.dart';
import 'package:evently_c21_online/ui/home/tabs/favorite_tab.dart';
import 'package:evently_c21_online/ui/home/tabs/home_tab.dart';
import 'package:evently_c21_online/ui/home/tabs/profile_tab.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> tabs = [
      const HomeTab(),
      FavoriteTab(),
      ProfileTab(),
    ];

    return Scaffold(
      body: tabs[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.eventManagement);
        },
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home_filled),
              label: context.localizations.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.favorite_border),
              activeIcon: const Icon(Icons.favorite),
              label: context.localizations.favorite,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: context.localizations.profile,
            ),
          ],
        ),
      ),
    );
  }
}
