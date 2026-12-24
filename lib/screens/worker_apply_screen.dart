import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';

class WorkerApplyScreen extends StatefulWidget {
  const WorkerApplyScreen({super.key});

  @override
  State<WorkerApplyScreen> createState() => _WorkerApplyScreenState();
}

class _WorkerApplyScreenState extends State<WorkerApplyScreen> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _yearsCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  List<Map<String, dynamic>> _categories = [];
  Map<String, dynamic>? _existing;
  int? _categoryId;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _phoneCtrl.dispose();
    _yearsCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) throw Exception('Not logged in');
      final existing = await supabase
          .from('workers')
          .select('name, approval_status')
          .eq('user_id', uid)
          .maybeSingle();
      final cats = await supabase.from('categories').select().eq('is_active', true).order('id');
      final meta = supabase.auth.currentUser?.userMetadata;
      if (!mounted) return;
      setState(() {
        _existing = existing;
        _categories = List<Map<String, dynamic>>.from(cats);
        if (_nameCtrl.text.isEmpty) {
          _nameCtrl.text = (meta?['full_name'] ?? '').toString();
        }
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

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final price = num.tryParse(_priceCtrl.text.trim());
    final years = int.tryParse(_yearsCtrl.text.trim()) ?? 0;

    if (name.isEmpty) {
      setState(() => _error = 'Please enter your name');
      return;
    }
    if (_categoryId == null) {
      setState(() => _error = 'Please choose what you do');
      return;
    }
    if (price == null || price <= 0) {
      setState(() => _error = 'Please enter your starting price in Rand');
      return;
    }
    if (digits.length < 9) {
      setState(() => _error = 'Please enter a valid phone number');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final uid = supabase.auth.currentUser?.id;
      if (uid == null) throw Exception('Not logged in');
      await supabase.from('workers').insert({
        'user_id': uid,
        'name': name,
        'category_id': _categoryId,
        'bio': _bioCtrl.text.trim(),
        'skills': <String>[],
        'base_price_zar': price,
        'phone': phone,
        'years_experience': years,
        'approval_status': 'pending',
      });
      await _load();
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not send your application. Please try again.');
    }
    if (mounted) setState(() => _submitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: const BackButton(color: AppColors.charcoal),
        title: const Text('Become a worker', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _existing != null
              ? _statusView()
              : _form(),
    );
  }

  Widget _statusView() {
    final status = (_existing?['approval_status'] ?? 'pending').toString();
    String title;
    String body;
    IconData icon;
    Color color;
    if (status == 'approved') {
      title = 'You are listed';
      body = 'Customers can now find and book you. We will contact you on the phone number you gave us when a job comes in.';
      icon = Icons.check_circle;
      color = AppColors.green;
    } else if (status == 'rejected') {
      title = 'Application not approved';
      body = 'We could not approve this application. Contact us from Help and Support if you would like to know why.';
      icon = Icons.cancel;
      color = Colors.red;
    } else {
      title = 'Application received';
      body = 'We review every application before it goes live. We will contact you on the phone number you gave us.';
      icon = Icons.hourglass_top;
      color = AppColors.gold;
    }
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 56),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.charcoal)),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.grey, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 16),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.charcoal)),
    );
  }

  Widget _field(TextEditingController c, String hint, {TextInputType? keyboard, int lines = 1}) {
    return TextField(
      controller: c,
      keyboardType: keyboard,
      maxLines: lines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _categoryChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _categories.map((c) {
        final selected = _categoryId == c['id'];
        return ChoiceChip(
          label: Text(
            (c['name'] ?? '').toString(),
            style: TextStyle(color: selected ? Colors.white : AppColors.charcoal, fontSize: 12.5),
          ),
          selected: selected,
          selectedColor: AppColors.navy,
          backgroundColor: Colors.white,
          showCheckmark: false,
          onSelected: (_) => setState(() {
            _categoryId = c['id'] as int;
            _error = null;
          }),
        );
      }).toList(),
    );
  }

  Widget _form() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Offer your services to customers on ComeWork. We review every application before it goes live.',
            style: TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.45),
          ),
          _label('Your name'),
          _field(_nameCtrl, 'Full name'),
          _label('What do you do?'),
          _categoryChips(),
          _label('Starting price (Rand)'),
          _field(_priceCtrl, 'e.g. 350', keyboard: TextInputType.number),
          _label('Phone number'),
          _field(_phoneCtrl, 'e.g. 082 123 4567', keyboard: TextInputType.phone),
          _label('Years of experience'),
          _field(_yearsCtrl, 'e.g. 3', keyboard: TextInputType.number),
          _label('About you (optional)'),
          _field(_bioCtrl, 'Tell customers what you do and what makes you reliable', lines: 4),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12.5)),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _submitting
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Send application', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
