import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'post_job_screen.dart';

const _homeIcons = {
  'cleaning_services': Icons.cleaning_services,
  'plumbing': Icons.plumbing,
  'bolt': Icons.bolt,
  'construction': Icons.construction,
  'grass': Icons.grass,
  'local_shipping': Icons.local_shipping,
  'menu_book': Icons.menu_book,
  'camera_alt': Icons.camera_alt,
  'content_cut': Icons.content_cut,
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await supabase.from('categories').select().eq('is_active', true).order('id');
      if (!mounted) return;
      setState(() {
        _categories = List<Map<String, dynamic>>.from(data);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String _firstName() {
    final meta = supabase.auth.currentUser?.userMetadata;
    final full = (meta?['full_name'] ?? '').toString().trim();
    if (full.isEmpty) return '';
    return full.split(' ').first;
  }

  void _openPost([String? category]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PostJobScreen(initialCategory: category)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 24),
              const Text(
                'What do you need help with?',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: AppColors.charcoal),
              ),
              const SizedBox(height: 16),
              _postButton(),
              const SizedBox(height: 28),
              const Text(
                'Browse services',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.charcoal),
              ),
              const SizedBox(height: 14),
              _servicesGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final name = _firstName();
    final title = name.isEmpty ? '${_greeting()} 👋' : '${_greeting()}, $name 👋';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.charcoal)),
              const SizedBox(height: 4),
              const Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: AppColors.grey),
                  SizedBox(width: 4),
                  Text('Sandton, Johannesburg', style: TextStyle(fontSize: 12.5, color: AppColors.grey)),
                ],
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new notifications')),
            );
          },
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.notifications_none, color: AppColors.charcoal, size: 22),
          ),
        ),
      ],
    );
  }

  Widget _postButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _openPost(),
        icon: const Icon(Icons.camera_alt_outlined, size: 20),
        label: const Text('Post a Job', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.navy,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Widget _servicesGrid() {
    if (_loading) {
      return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
    }
    final tiles = <Widget>[
      ..._categories.map((c) {
        final name = (c['name'] ?? '').toString();
        return _tile(_homeIcons[c['icon']] ?? Icons.build, name, () => _openPost(name));
      }),
      _tile(Icons.more_horiz, 'Other', () => _openPost()),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 8,
      childAspectRatio: 0.72,
      children: tiles,
    );
  }

  Widget _tile(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, color: AppColors.navy, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: AppColors.charcoal),
          ),
        ],
      ),
    );
  }
}
