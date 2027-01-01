import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'offers_screen.dart';
import 'confirm_booking_screen.dart';

class WorkerProfileScreen extends StatefulWidget {
  final Offer offer;
  const WorkerProfileScreen({super.key, required this.offer});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  bool _choosing = false;
  String? _error;

  Future<void> _chooseWorker() async {
    setState(() {
      _choosing = true;
      _error = null;
    });
    try {
      await supabase.from('jobs').update({
        'worker_id': widget.offer.workerId,
      }).eq('id', widget.offer.jobId);

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ConfirmBookingScreen(offer: widget.offer)),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _choosing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: AppColors.navy,
            child: Stack(
              children: [
                const Center(child: Icon(Icons.person, color: Colors.white38, size: 80)),
                Positioned(
                  top: 40,
                  left: 12,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(child: Text(offer.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19, color: AppColors.charcoal))),
                    if (offer.verified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, color: AppColors.green, size: 18),
                    ],
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.green.withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                      child: const Text('Available now', style: TextStyle(color: AppColors.green, fontSize: 10.5, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text('${offer.role}  •  ${offer.years} years experience', style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  _verifiedNote(offer.verified),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _stat(Icons.star, '${offer.rating}', 'Rating'),
                      _stat(Icons.check_circle, '${offer.reviews}', 'Jobs done'),
                      _stat(Icons.timer, offer.eta, 'Response'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('About', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppColors.charcoal)),
                  const SizedBox(height: 6),
                  Text(offer.bio, style: const TextStyle(fontSize: 13, color: AppColors.grey, height: 1.4)),
                  const SizedBox(height: 18),
                  const Text('Skills', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppColors.charcoal)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: offer.skills
                        .map((s) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
                              child: Text(s, style: const TextStyle(fontSize: 11.5, color: AppColors.charcoal)),
                            ))
                        .toList(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text('Error: $_error', style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('R${offer.price}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.charcoal)),
                      const Text("Worker's offer", style: TextStyle(fontSize: 10.5, color: AppColors.grey)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _choosing ? null : _chooseWorker,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _choosing
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('Choose ${offer.name.split(' ').first}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _verifiedNote(bool verified) {
    if (verified) {
      return Row(
        children: const [
          Icon(Icons.verified_user, size: 14, color: AppColors.green),
          SizedBox(width: 5),
          Text('ID checked by ComeWork', style: TextStyle(fontSize: 12, color: AppColors.green, fontWeight: FontWeight.w600)),
        ],
      );
    }
    return Row(
      children: const [
        Icon(Icons.info_outline, size: 14, color: AppColors.grey),
        SizedBox(width: 5),
        Text('Not verified yet', style: TextStyle(fontSize: 12, color: AppColors.grey)),
      ],
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.gold, size: 18),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.charcoal)),
          Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.grey)),
        ],
      ),
    );
  }
}
