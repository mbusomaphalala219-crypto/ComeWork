import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'welcome_screen.dart';
import 'info_screen.dart';
import 'worker_apply_screen.dart';

const _helpSections = [
  [
    'How do I book a professional?',
    'Tap Post a Job, choose a category, describe what you need, and pick a professional from the offers. Then confirm the booking.'
  ],
  [
    'How do I pay?',
    'During this early test, payment is arranged directly with the professional, in person or by EFT. In-app payment is coming later.'
  ],
  [
    'How do I cancel?',
    'Open your booking from the Bookings tab and tap Cancel. If it is close to the start time, please also message the professional.'
  ],
  [
    'My professional did not show up',
    'Message them in Chat first. If you cannot reach them, contact us using the buttons above and we will help.'
  ],
  [
    'How do I offer my services?',
    'Open Profile and tap Become a worker. Fill in the form and we will review your application before it goes live.'
  ],
];

const _privacySections = [
  [
    'Early test version',
    'ComeWork is currently being tested with a small group. This policy explains in plain language what we collect and why. It may change as the app grows.'
  ],
  [
    'What we collect',
    'Your email address and password (stored securely), the jobs you post (title, description, address, photos), your bookings, and the chat messages you send inside the app. If you apply as a worker, we also collect your name, phone number, price and experience.'
  ],
  [
    'Why we collect it',
    'To create your account, match you with professionals, let you and your professional communicate, and improve the app.'
  ],
  [
    'Who can see it',
    'Your job details and chat messages are visible to you and to the professional assigned to that job. A worker profile, including the phone number, is visible to customers once approved. We do not sell your personal information.'
  ],
  [
    'Your rights',
    'You can ask us to see, correct or delete your information at any time by contacting us using the details on the Help and Support page.'
  ],
  [
    'Contact',
    'For privacy questions, use the contact details on the Help and Support page.'
  ],
];

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _jobCount = 0;
  String? _workerStatus;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Not logged in');
      final jobs = await supabase.from('jobs').select('id').eq('customer_id', userId);
      final worker = await supabase
          .from('workers')
          .select('approval_status')
          .eq('user_id', userId)
          .maybeSingle();
      if (!mounted) return;
      setState(() {
        _jobCount = (jobs as List).length;
        _workerStatus = worker?['approval_status']?.toString();
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _signOut() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  void _openInfo(String title, List<List<String>> sections, bool contact) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InfoScreen(title: title, sections: sections, showContact: contact),
      ),
    );
  }

  Future<void> _openWorker() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WorkerApplyScreen()),
    );
    _loadStats();
  }

  String _workerLabel() {
    if (_workerStatus == 'approved') return 'Worker profile: listed';
    if (_workerStatus == 'pending') return 'Worker application: pending';
    if (_workerStatus == 'rejected') return 'Worker application: not approved';
    return 'Become a worker';
  }

  @override
  Widget build(BuildContext context) {
    final email = supabase.auth.currentUser?.email ?? 'Unknown';
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        title: const Text('Profile', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(email),
                  const SizedBox(height: 24),
                  _stats(),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text('Error: $_error', style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ],
                  const SizedBox(height: 24),
                  _menuItem(Icons.handyman_outlined, _workerLabel(), _openWorker),
                  _menuItem(Icons.help_outline, 'Help & Support', () => _openInfo('Help & Support', _helpSections, true)),
                  _menuItem(Icons.privacy_tip_outlined, 'Privacy Policy', () => _openInfo('Privacy Policy', _privacySections, false)),
                  const SizedBox(height: 16),
                  _signOutButton(),
                ],
              ),
            ),
    );
  }

  Widget _header(String email) {
    return Center(
      child: Column(
        children: [
          const CircleAvatar(radius: 40, backgroundColor: AppColors.navy, child: Icon(Icons.person, color: Colors.white, size: 40)),
          const SizedBox(height: 12),
          Text(email, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.charcoal)),
          const SizedBox(height: 4),
          const Text('ComeWork Customer', style: TextStyle(fontSize: 12.5, color: AppColors.grey)),
        ],
      ),
    );
  }

  Widget _stats() {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text('$_jobCount', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.charcoal)),
          const Text('Jobs posted', style: TextStyle(fontSize: 11.5, color: AppColors.grey)),
        ],
      ),
    );
  }

  Widget _signOutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _signOut,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.red),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.navy, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 13.5, color: AppColors.charcoal))),
              const Icon(Icons.chevron_right, color: AppColors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
