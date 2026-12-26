import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'offers_screen.dart';
import 'tracking_screen.dart';
import 'post_job_screen.dart' show formatWhen;

class ConfirmBookingScreen extends StatefulWidget {
  final Offer offer;
  const ConfirmBookingScreen({super.key, required this.offer});

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  Map<String, dynamic>? _job;
  bool _loading = true;
  bool _confirming = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadJob();
  }

  Future<void> _loadJob() async {
    try {
      final data = await supabase.from('jobs').select().eq('id', widget.offer.jobId).single();
      if (!mounted) return;
      setState(() {
        _job = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _confirm() async {
    setState(() {
      _confirming = true;
      _error = null;
    });
    try {
      await supabase.from('jobs').update({
        'price_zar': widget.offer.price,
        'status': 'requested',
      }).eq('id', widget.offer.jobId);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => TrackingScreen(jobId: widget.offer.jobId)),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
    if (mounted) setState(() => _confirming = false);
  }

  String _whenText() {
    final raw = _job?['scheduled_at'];
    if (raw == null) return 'As soon as possible';
    try {
      return formatWhen(DateTime.parse(raw.toString()).toLocal());
    } catch (_) {
      return 'As soon as possible';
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
        title: const Text('Confirm Request', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(child: _content()),
                _bottomBar(),
              ],
            ),
    );
  }

  Widget _content() {
    final o = widget.offer;
    final title = _job?['description']?.toString().split(' - ').first ?? '';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('JOB SUMMARY', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.grey)),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.charcoal)),
          const SizedBox(height: 4),
          Text('${_job?['address_text'] ?? ''}', style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.event, size: 13, color: AppColors.gold),
              const SizedBox(width: 4),
              Text(_whenText(), style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
            ],
          ),
          const SizedBox(height: 20),
          const Text('PROFESSIONAL', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.grey)),
          const SizedBox(height: 8),
          _workerCard(o),
          const SizedBox(height: 20),
          _priceRow("Worker's price", 'R${o.price}', false),
          const SizedBox(height: 6),
          _priceRow('ComeWork service fee', 'R0', false),
          const Divider(height: 24),
          _priceRow('Total', 'R${o.price}', true),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'This sends a request to the professional. They will confirm with you before the job is booked. Payment is arranged directly with them.',
              style: TextStyle(fontSize: 11.5, color: AppColors.charcoal, height: 1.4),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text('Error: $_error', style: const TextStyle(color: Colors.red, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _workerCard(Offer o) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 22, backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${o.seed}')),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(o.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal)),
                Text('${o.role}  •  ${o.eta}', style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
              ],
            ),
          ),
          Text(o.rating > 0 ? '★ ${o.rating}' : 'New', style: const TextStyle(fontSize: 12.5, color: AppColors.charcoal)),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, bool bold) {
    final style = TextStyle(
      fontSize: bold ? 15 : 13,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
      color: bold ? AppColors.charcoal : AppColors.grey,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }

  Widget _bottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      color: Colors.white,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _confirming ? null : _confirm,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _confirming
            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('Send request', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
      ),
    );
  }
}
