import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'offers_screen.dart';

const _categoryIcons = {
  'cleaning_services': Icons.cleaning_services,
  'plumbing': Icons.plumbing,
  'bolt': Icons.bolt,
  'construction': Icons.construction,
  'grass': Icons.grass,
  'local_shipping': Icons.local_shipping,
  'menu_book': Icons.menu_book,
  'camera_alt': Icons.camera_alt,
};

String formatWhen(DateTime d) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${days[d.weekday - 1]} ${d.day} ${months[d.month - 1]}, $hh:$mm';
}

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  int _step = 0;
  bool _asap = true;
  DateTime? _scheduledAt;
  bool _posting = false;
  bool _titleEdited = false;
  String? _error;

  List<Map<String, dynamic>> _categories = [];
  bool _loadingCategories = true;
  int? _categoryId;
  String _categoryName = '';

  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _addressController = TextEditingController(text: 'Sandton, Johannesburg');

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final data = await supabase.from('categories').select().eq('is_active', true).order('id');
      if (!mounted) return;
      setState(() {
        _categories = List<Map<String, dynamic>>.from(data);
        _loadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loadingCategories = false;
      });
    }
  }

  void _pickCategory(Map<String, dynamic> c) {
    setState(() {
      _categoryId = c['id'] as int;
      _categoryName = (c['name'] ?? '').toString();
      _error = null;
      if (!_titleEdited) {
        _titleController.text = '$_categoryName job';
      }
    });
  }

  Future<void> _pickSchedule() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _scheduledAt != null
          ? TimeOfDay(hour: _scheduledAt!.hour, minute: _scheduledAt!.minute)
          : const TimeOfDay(hour: 9, minute: 0),
    );
    if (time == null || !mounted) return;
    setState(() {
      _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _error = null;
    });
  }

  Future<void> _next() async {
    if (_step == 0) {
      if (_categoryId == null) {
        setState(() => _error = 'Please select a category');
        return;
      }
      if (_titleController.text.trim().isEmpty) {
        setState(() => _error = 'Please enter a job title');
        return;
      }
    }
    if (_step == 1 && !_asap) {
      if (_scheduledAt == null) {
        setState(() => _error = 'Please choose a date and time');
        return;
      }
      if (_scheduledAt!.isBefore(DateTime.now())) {
        setState(() => _error = 'Please choose a time in the future');
        return;
      }
    }
    if (_step < 2) {
      setState(() {
        _step++;
        _error = null;
      });
      return;
    }
    await _post();
  }

  Future<void> _post() async {
    setState(() {
      _posting = true;
      _error = null;
    });
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Not logged in');

      final title = _titleController.text.trim();
      final desc = _descController.text.trim();
      final fullDescription = desc.isEmpty ? title : '$title - $desc';

      final inserted = await supabase.from('jobs').insert({
        'customer_id': userId,
        'category_id': _categoryId,
        'description': fullDescription,
        'address_text': _addressController.text.trim(),
        'status': 'requested',
        'location_lat': -26.1076,
        'location_lng': 28.0567,
        'scheduled_at': _asap ? null : _scheduledAt!.toUtc().toIso8601String(),
      }).select().single();

      final jobId = inserted['id'] as String;
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OffersScreen(jobId: jobId, categoryId: _categoryId!)),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
    if (mounted) setState(() => _posting = false);
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: BackButton(color: AppColors.charcoal, onPressed: _back),
        title: const Text('Post a Job', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stepper(),
            const SizedBox(height: 24),
            Expanded(child: SingleChildScrollView(child: _currentStep())),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text('Error: $_error', style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            _nextButton(),
          ],
        ),
      ),
    );
  }

  Widget _currentStep() {
    if (_step == 0) return _detailsStep();
    if (_step == 1) return _locationStep();
    return _reviewStep();
  }

  Widget _stepper() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _stepCircle(0, 'Details'),
        _stepCircle(1, 'Location'),
        _stepCircle(2, 'Review'),
      ],
    );
  }

  Widget _stepCircle(int index, String label) {
    final active = _step >= index;
    return Column(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: active ? AppColors.gold : AppColors.border,
          child: Text(
            '${index + 1}',
            style: TextStyle(color: active ? Colors.white : AppColors.grey, fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 11, color: active ? AppColors.charcoal : AppColors.grey)),
      ],
    );
  }

  Widget _nextButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _posting ? null : _next,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: _posting
            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(
                _step < 2 ? 'Next' : 'Confirm & Post',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
              ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.charcoal));
  }

  Widget _categoryTile(Map<String, dynamic> c) {
    final selected = _categoryId == c['id'];
    final icon = _categoryIcons[c['icon']] ?? Icons.build;
    return GestureDetector(
      onTap: () => _pickCategory(c),
      child: Container(
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.navy : AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? Colors.white : AppColors.navy, size: 22),
            const SizedBox(height: 6),
            Text(
              c['name'] ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                color: selected ? Colors.white : AppColors.charcoal,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Category'),
        const SizedBox(height: 10),
        _loadingCategories
            ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
            : Wrap(spacing: 10, runSpacing: 10, children: _categories.map(_categoryTile).toList()),
        const SizedBox(height: 20),
        _label('Job title'),
        const SizedBox(height: 6),
        TextField(
          controller: _titleController,
          onChanged: (_) => _titleEdited = true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Pick a category or type your own title',
          ),
        ),
        const SizedBox(height: 16),
        _label('Description (optional)'),
        const SizedBox(height: 6),
        TextField(
          controller: _descController,
          maxLines: 4,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Describe what you need done, so the professional knows what to expect...',
          ),
        ),
      ],
    );
  }

  Widget _whenTile(String label, IconData icon, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.navy : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? AppColors.navy : AppColors.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? Colors.white : AppColors.navy, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.charcoal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Address'),
        const SizedBox(height: 6),
        TextField(controller: _addressController, decoration: const InputDecoration(border: OutlineInputBorder())),
        const SizedBox(height: 20),
        _label('When do you need it?'),
        const SizedBox(height: 10),
        Row(
          children: [
            _whenTile('Now (ASAP)', Icons.bolt, _asap, () => setState(() {
                  _asap = true;
                  _error = null;
                })),
            const SizedBox(width: 12),
            _whenTile('Schedule', Icons.event, !_asap, () => setState(() {
                  _asap = false;
                  _error = null;
                })),
          ],
        ),
        if (!_asap) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickSchedule,
              icon: const Icon(Icons.calendar_month, size: 18),
              label: Text(_scheduledAt == null ? 'Choose date and time' : formatWhen(_scheduledAt!)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.gold),
          const SizedBox(width: 4),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5, color: AppColors.grey))),
        ],
      ),
    );
  }

  Widget _reviewStep() {
    final desc = _descController.text.trim();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _titleController.text.trim(),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.charcoal),
          ),
          if (desc.isNotEmpty) Text(desc, style: const TextStyle(fontSize: 12.5, color: AppColors.grey)),
          const SizedBox(height: 6),
          _infoRow(Icons.category, _categoryName),
          _infoRow(Icons.location_on, _addressController.text.trim()),
          _infoRow(
            _asap ? Icons.bolt : Icons.event,
            _asap ? 'As soon as possible' : formatWhen(_scheduledAt!),
          ),
        ],
      ),
    );
  }
}
