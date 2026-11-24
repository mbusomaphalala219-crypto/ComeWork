import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'tracking_screen.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  List<Map<String, dynamic>> _bookings = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Not logged in');

      final jobs = await supabase
          .from('jobs')
          .select()
          .eq('customer_id', userId)
          .order('requested_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _bookings = List<Map<String, dynamic>>.from(jobs);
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

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed':
        return AppColors.gold;
      case 'completed':
        return AppColors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        title: const Text('Bookings', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _bookings.isEmpty
                  ? const Center(child: Text('No bookings yet.'))
                  : RefreshIndicator(
                      onRefresh: _loadBookings,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(20),
                        itemCount: _bookings.length,
                        itemBuilder: (context, i) => _card(_bookings[i]),
                      ),
                    ),
    );
  }

  Widget _card(Map<String, dynamic> job) {
    final status = job['status']?.toString() ?? 'requested';
    final color = _statusColor(status);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          if (job['worker_id'] != null) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TrackingScreen(jobId: job['id'] as String)),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job['description']?.toString().split(' - ').first ?? 'Job',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppColors.charcoal),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                    child: Text(status, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 13, color: AppColors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(job['address_text'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                  ),
                ],
              ),
              if (job['price_zar'] != null) ...[
                const SizedBox(height: 6),
                Text('R${job['price_zar']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.charcoal)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
