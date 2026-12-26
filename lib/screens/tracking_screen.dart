import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'chat_screen.dart';

const _statusSteps = ['requested', 'confirmed', 'on_the_way', 'arrived', 'completed'];
const _statusLabels = {
  'requested': 'Request sent',
  'confirmed': 'Accepted',
  'on_the_way': 'On the way',
  'arrived': 'Arrived',
  'completed': 'Completed',
};

class TrackingScreen extends StatefulWidget {
  final String jobId;
  const TrackingScreen({super.key, required this.jobId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  Map<String, dynamic>? _job;
  String _workerName = 'Your professional';
  String _workerRole = 'Professional';
  String? _workerPhone;
  bool _loading = true;
  bool _updating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadJob();
  }

  Future<void> _loadJob() async {
    try {
      final job = await supabase.from('jobs').select().eq('id', widget.jobId).single();
      var workerName = 'Your professional';
      var workerRole = 'Professional';
      String? workerPhone;
      if (job['worker_id'] != null) {
        final worker = await supabase
            .from('workers')
            .select('name, phone, category_id')
            .eq('id', job['worker_id'])
            .single();
        workerName = worker['name'] ?? workerName;
        workerPhone = worker['phone'];
        if (worker['category_id'] != null) {
          final cat = await supabase
              .from('categories')
              .select('name')
              .eq('id', worker['category_id'])
              .single();
          workerRole = (cat['name'] ?? workerRole).toString();
        }
      }
      if (!mounted) return;
      setState(() {
        _job = job;
        _workerName = workerName;
        _workerRole = workerRole;
        _workerPhone = workerPhone;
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

  Future<void> _advanceStatus() async {
    final current = _job?['status'] ?? 'requested';
    final idx = _statusSteps.indexOf(current);
    if (idx == -1 || idx >= _statusSteps.length - 1) return;
    setState(() => _updating = true);
    try {
      await supabase.from('jobs').update({'status': _statusSteps[idx + 1]}).eq('id', widget.jobId);
      await _loadJob();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
    if (mounted) setState(() => _updating = false);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _callWorker() async {
    final phone = _workerPhone;
    if (phone == null || phone.isEmpty) {
      _toast('No phone number on file for this worker.');
      return;
    }
    var ok = false;
    try {
      ok = await launchUrl(Uri(scheme: 'tel', path: phone));
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) _toast('Could not open the dialer. Call $phone.');
  }

  Future<void> _cancel() async {
    await supabase.from('jobs').update({'status': 'cancelled'}).eq('id', widget.jobId);
    await _loadJob();
  }

  String _headline(String status, bool cancelled) {
    if (cancelled) return 'This request was cancelled.';
    if (status == 'requested') return 'Waiting for $_workerName to accept';
    return '$_workerName: ${_statusLabels[status] ?? status}';
  }

  String _subline(String status) {
    if (status == 'requested') {
      return 'We have sent your request. The professional will contact you to confirm. You can also call them.';
    }
    return 'Please be ready at the scheduled time.';
  }

  @override
  Widget build(BuildContext context) {
    final status = _job?['status']?.toString() ?? 'requested';
    final idx = _statusSteps.indexOf(status).clamp(0, _statusSteps.length - 1);
    final done = status == 'completed';
    final cancelled = status == 'cancelled';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: const BackButton(color: AppColors.charcoal),
        title: const Text('Request status', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _body(status, idx, done, cancelled),
    );
  }

  Widget _body(String status, int idx, bool done, bool cancelled) {
    final active = !done && !cancelled;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _workerCard(status, cancelled),
          const SizedBox(height: 20),
          if (!cancelled) _progress(idx),
          const SizedBox(height: 24),
          Text(
            _headline(status, cancelled),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal),
          ),
          const SizedBox(height: 4),
          if (active) Text(_subline(status), style: const TextStyle(fontSize: 12, color: AppColors.grey, height: 1.4)),
          const Spacer(),
          if (active) _simulateButton(idx),
          _actions(active),
        ],
      ),
    );
  }

  Widget _workerCard(String status, bool cancelled) {
    final color = cancelled ? Colors.red : AppColors.gold;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 22, child: Icon(Icons.person)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_workerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal)),
                Text(_workerRole, style: const TextStyle(fontSize: 11.5, color: AppColors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(
              cancelled ? 'Cancelled' : (_statusLabels[status] ?? status),
              style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _progress(int idx) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('STATUS', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.grey)),
        const SizedBox(height: 12),
        Row(
          children: List.generate(_statusSteps.length, (i) {
            final reached = i <= idx;
            return Expanded(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: reached ? AppColors.green : AppColors.border,
                    child: reached
                        ? const Icon(Icons.check, color: Colors.white, size: 14)
                        : Text('${i + 1}', style: const TextStyle(fontSize: 10, color: AppColors.grey)),
                  ),
                  if (i < _statusSteps.length - 1)
                    Expanded(child: Container(height: 2, color: i < idx ? AppColors.green : AppColors.border)),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _statusSteps
              .map((s) => Text(_statusLabels[s] ?? s, style: const TextStyle(fontSize: 9, color: AppColors.grey)))
              .toList(),
        ),
      ],
    );
  }

  Widget _simulateButton(int idx) {
    final next = _statusLabels[_statusSteps[(idx + 1).clamp(0, _statusSteps.length - 1)]];
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _updating ? null : _advanceStatus,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.navy),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _updating
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : Text('Test only: mark as "$next"', style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700, fontSize: 12.5)),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Temporary control. The worker app will send real updates later.',
          style: TextStyle(fontSize: 10, color: AppColors.grey, fontStyle: FontStyle.italic),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _actions(bool active) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _actionButton(Icons.call, 'Call', AppColors.navy, _callWorker),
        _actionButton(Icons.chat, 'Chat', AppColors.navy, () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(jobId: widget.jobId)));
        }),
        if (active) _actionButton(Icons.close, 'Cancel', Colors.red, _cancel),
      ],
    );
  }

  Widget _actionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(radius: 22, backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color, size: 18)),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: color, fontSize: 11)),
        ],
      ),
    );
  }
}
