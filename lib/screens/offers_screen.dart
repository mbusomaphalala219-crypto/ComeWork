import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'worker_profile_screen.dart';

class Offer {
  final String workerId;
  final String jobId;
  final String name;
  final String seed;
  final double rating;
  final int reviews;
  final int? responseMin;
  final int price;
  final bool best;
  final bool verified;
  final String role;
  final String bio;
  final List<String> skills;
  final int years;
  const Offer({
    required this.workerId,
    required this.jobId,
    required this.name,
    required this.seed,
    required this.rating,
    required this.reviews,
    required this.responseMin,
    required this.price,
    required this.best,
    required this.verified,
    required this.role,
    required this.bio,
    required this.skills,
    required this.years,
  });

  String get eta => responseMin == null ? 'New' : '$responseMin min away';
}

class OffersScreen extends StatefulWidget {
  final String jobId;
  final int categoryId;
  const OffersScreen({super.key, required this.jobId, required this.categoryId});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  List<Offer> _offers = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  Future<void> _loadOffers() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cat = await supabase
          .from('categories')
          .select('name')
          .eq('id', widget.categoryId)
          .single();
      final role = (cat['name'] ?? 'Professional').toString();

      final data = await supabase
          .from('workers')
          .select()
          .eq('category_id', widget.categoryId)
          .eq('available', true)
          .eq('approval_status', 'approved')
          .order('verified', ascending: false)
          .order('rating', ascending: false);

      final offers = (data as List).asMap().entries.map((entry) {
        final i = entry.key;
        final w = entry.value;
        final rating = ((w['rating'] as num?) ?? 0).toDouble();
        return Offer(
          workerId: w['id'],
          jobId: widget.jobId,
          name: w['name'],
          seed: w['name'].toString().split(' ').first.toLowerCase(),
          rating: rating,
          reviews: w['jobs_done'] ?? 0,
          responseMin: w['response_time_min'] as int?,
          price: (w['base_price_zar'] as num).toInt(),
          best: i == 0 && rating > 0,
          verified: (w['verified'] ?? false) == true,
          role: role,
          bio: (w['bio'] ?? '').toString(),
          skills: List<String>.from(w['skills'] ?? []),
          years: (w['years_experience'] ?? 0) as int,
        );
      }).toList();

      setState(() {
        _offers = offers;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _subline(Offer o) {
    final rated = o.reviews > 0 || o.rating > 0;
    final left = rated ? '★ ${o.rating} (${o.reviews})' : 'New on ComeWork';
    return o.responseMin == null ? left : '$left  •  ${o.eta}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: const BackButton(color: AppColors.charcoal),
        title: const Text('Offers for your job', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _offers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('No professionals available yet for this category.'),
                          const SizedBox(height: 12),
                          ElevatedButton(onPressed: _loadOffers, child: const Text('Check again')),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(16)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Great! ${_offers.length} professional${_offers.length == 1 ? '' : 's'}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                                    const Text('interested in your job', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                                    const SizedBox(height: 4),
                                    const Text('Compare offers and choose the best one.', style: TextStyle(color: Colors.white60, fontSize: 11.5)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.emoji_events_rounded, color: AppColors.gold, size: 30),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._offers.map((o) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => WorkerProfileScreen(offer: o)),
                                ),
                                child: _offerCard(o),
                              ),
                            )),
                      ],
                    ),
    );
  }

  Widget _offerCard(Offer o) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          CircleAvatar(radius: 26, backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=${o.seed}')),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(o.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppColors.charcoal))),
                    if (o.verified) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, color: AppColors.green, size: 14),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(_subline(o), style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
                if (o.best) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
                    child: const Text('Best match', style: TextStyle(fontSize: 10, color: AppColors.gold, fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('R${o.price}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.charcoal)),
              const Text('Offer', style: TextStyle(fontSize: 10.5, color: AppColors.grey)),
            ],
          ),
        ],
      ),
    );
  }
}
