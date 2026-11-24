import 'package:flutter/material.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import 'post_job_screen.dart';

class ServiceCategory {
  final String name;
  final IconData icon;
  const ServiceCategory(this.name, this.icon);
}

const categories = [
  ServiceCategory('Plumbing', Icons.plumbing),
  ServiceCategory('Electrical', Icons.bolt),
  ServiceCategory('Cleaning', Icons.cleaning_services),
  ServiceCategory('Carpentry', Icons.carpenter),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fullName = supabase.auth.currentUser?.userMetadata?['full_name'] as String?;
    final firstName = (fullName != null && fullName.isNotEmpty) ? fullName.split(' ').first : 'there';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Good morning, $firstName 👋',
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.charcoal)),
                      const SizedBox(height: 4),
                      const Row(
                        children: [
                          Icon(Icons.location_on, size: 14, color: AppColors.grey),
                          SizedBox(width: 3),
                          Text('Sandton, Johannesburg', style: TextStyle(color: AppColors.grey, fontSize: 12.5)),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
                  child: const Icon(Icons.notifications_none_rounded, color: AppColors.charcoal, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text('What do you need help with?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PostJobScreen()),
                  );
                },
                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                label: const Text('Post a Job'),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Popular Services', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.charcoal)),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 14,
                crossAxisSpacing: 8,
                childAspectRatio: 0.8,
              ),
              itemBuilder: (context, i) {
                final cat = categories[i];
                return Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
                      child: Icon(cat.icon, color: AppColors.navy, size: 22),
                    ),
                    const SizedBox(height: 6),
                    Text(cat.name, style: const TextStyle(fontSize: 11, color: AppColors.charcoal), textAlign: TextAlign.center),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
