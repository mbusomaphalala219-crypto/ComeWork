import 'package:flutter/material.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import 'offers_screen.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  int _step = 0;
  bool _asap = true;
  bool _posting = false;
  String? _error;

  final _titleController = TextEditingController(text: 'Fix leaking kitchen sink');
  final _descController = TextEditingController(text: 'The sink is leaking underneath.');
  final _addressController = TextEditingController(text: 'Sandton, Johannesburg');

  Future<void> _next() async {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    setState(() {
      _posting = true;
      _error = null;
    });
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Not logged in');

      await supabase.from('jobs').insert({
        'customer_id': userId,
        'category_id': 2, // Plumbing, from our categories table
        'description': '${_titleController.text} - ${_descController.text}',
        'location_lat': -26.1076,
        'location_lng': 28.0567,
        'address_text': _addressController.text,
        'status': 'requested',
      });

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OffersScreen()),
        );
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.charcoal),
          onPressed: () => _step == 0 ? Navigator.pop(context) : setState(() => _step--),
        ),
        title: const Text('Post a Job', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _stepper(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _step == 0
                  ? _detailsStep()
                  : _step == 1
                      ? _locationStep()
                      : _reviewStep(),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(_error!, style: const TextStyle(color: AppColors.rust, fontSize: 11.5)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _posting ? null : _next,
                child: _posting
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.navy))
                    : Text(_step < 2 ? 'Next' : 'Confirm & Post'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepper() {
    final labels = ['Details', 'Location', 'Review'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          final active = i <= _step;
          return Row(
            children: [
              Column(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: active ? AppColors.gold : AppColors.border,
                    child: Text('${i + 1}', style: TextStyle(color: active ? AppColors.navy : AppColors.grey, fontWeight: FontWeight.w700, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                  Text(labels[i], style: TextStyle(fontSize: 10.5, color: active ? AppColors.charcoal : AppColors.grey)),
                ],
              ),
              if (i < 2) Container(width: 36, height: 1.4, color: i < _step ? AppColors.gold : AppColors.border, margin: const EdgeInsets.only(bottom: 16)),
            ],
          );
        }),
      ),
    );
  }

  Widget _detailsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('What do you need help with?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal)),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        const Text('Describe more (optional)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal)),
        const SizedBox(height: 8),
        TextField(
          controller: _descController,
          maxLines: 4,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
        ),
        const SizedBox(height: 20),
        const Text('When do you need it?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _timingCard('ASAP', 'As soon as possible', Icons.bolt_rounded, true)),
            const SizedBox(width: 10),
            Expanded(child: _timingCard('Schedule', 'Choose date & time', Icons.calendar_today_rounded, false)),
          ],
        ),
      ],
    );
  }

  Widget _timingCard(String title, String subtitle, IconData icon, bool asapOption) {
    final selected = _asap == asapOption;
    return InkWell(
      onTap: () => setState(() => _asap = asapOption),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.gold : AppColors.border, width: selected ? 1.6 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? AppColors.gold : AppColors.grey, size: 18),
                const SizedBox(width: 6),
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.charcoal)),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 10.5, color: AppColors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _locationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Where do you need this done?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal)),
        const SizedBox(height: 10),
        Container(
          height: 160,
          decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(14)),
          child: const Center(child: Icon(Icons.map_rounded, color: AppColors.grey, size: 40)),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _addressController,
          decoration: const InputDecoration(filled: true, fillColor: Colors.white, border: OutlineInputBorder(), labelText: 'Address'),
        ),
      ],
    );
  }

  Widget _reviewStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Review your job', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.charcoal)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_titleController.text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal)),
              const SizedBox(height: 6),
              Text(_descController.text, style: const TextStyle(fontSize: 12.5, color: AppColors.grey)),
              const Divider(height: 24),
              Row(children: [const Icon(Icons.location_on, size: 15, color: AppColors.gold), const SizedBox(width: 6), Text(_addressController.text, style: const TextStyle(fontSize: 12.5, color: AppColors.charcoal))]),
              const SizedBox(height: 8),
              Row(children: [
                Icon(_asap ? Icons.bolt_rounded : Icons.calendar_today_rounded, size: 15, color: AppColors.gold),
                const SizedBox(width: 6),
                Text(_asap ? 'ASAP' : 'Scheduled', style: const TextStyle(fontSize: 12.5, color: AppColors.charcoal)),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}
