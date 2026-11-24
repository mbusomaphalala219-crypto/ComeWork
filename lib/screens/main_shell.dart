import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'bookings_screen.dart';
import 'post_job_screen.dart';
import 'messages_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _screens = const [
    HomeScreen(),
    BookingsScreen(),
    SizedBox.shrink(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  void _openPostJob() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PostJobScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomAppBar(
        color: AppColors.navy,
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 66,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Home', 0),
              _navItem(Icons.calendar_today_rounded, 'Bookings', 1),
              _postJobButton(),
              _navItem(Icons.chat_bubble_rounded, 'Messages', 3),
              _navItem(Icons.person_rounded, 'Profile', 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int i) {
    final active = _index == i;
    final color = active ? AppColors.gold : Colors.white60;
    return InkWell(
      onTap: () => setState(() => _index = i),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _postJobButton() {
    return InkWell(
      onTap: _openPostJob,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
            child: const Icon(Icons.add, color: AppColors.navy, size: 24),
          ),
          const SizedBox(height: 3),
          const Text('Post a Job', style: TextStyle(color: AppColors.gold, fontSize: 10.5, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
