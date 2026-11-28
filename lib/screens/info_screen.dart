import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

const supportWhatsApp = '27783164820';
const supportEmail = 'mbusomaphalala219@gmail.com';

class InfoScreen extends StatelessWidget {
  final String title;
  final List<List<String>> sections;
  final bool showContact;
  const InfoScreen({
    super.key,
    required this.title,
    required this.sections,
    this.showContact = false,
  });

  Future<void> _open(BuildContext context, Uri uri, String failMessage) async {
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: const BackButton(color: AppColors.charcoal),
        title: Text(
          title,
          style: const TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _banner(),
          const SizedBox(height: 16),
          if (showContact) _contactCard(context),
          ...sections.map(_card),
          const SizedBox(height: 8),
          const Center(
            child: Text('ComeWork © 2026', style: TextStyle(fontSize: 10.5, color: AppColors.grey)),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _banner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(16)),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.handshake, color: AppColors.gold, size: 22),
          SizedBox(height: 8),
          Text('ComeWork', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
          SizedBox(height: 2),
          Text('Where Skills Meet Opportunity.', style: TextStyle(color: Colors.white70, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _card(List<String> s) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s[0], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: AppColors.charcoal)),
          const SizedBox(height: 6),
          Text(s[1], style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.45)),
        ],
      ),
    );
  }

  Widget _contactCard(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Talk to us', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.charcoal)),
          const SizedBox(height: 4),
          const Text('We reply as fast as we can.', style: TextStyle(fontSize: 12, color: AppColors.grey)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _open(
                context,
                Uri.parse('https://wa.me/$supportWhatsApp'),
                'Could not open WhatsApp. Message us on +$supportWhatsApp.',
              ),
              icon: const Icon(Icons.chat, size: 18),
              label: const Text('WhatsApp us'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.green, foregroundColor: Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _open(
                context,
                Uri(scheme: 'mailto', path: supportEmail),
                'Could not open your mail app. Email us at $supportEmail.',
              ),
              icon: const Icon(Icons.email_outlined, size: 18),
              label: const Text('Email us'),
            ),
          ),
        ],
      ),
    );
  }
}
