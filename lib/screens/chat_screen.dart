import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';

class ChatScreen extends StatefulWidget {
  final String jobId;
  const ChatScreen({super.key, required this.jobId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  List<Map<String, dynamic>> _msgs = [];
  String _workerName = 'Worker';
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final job = await supabase.from('jobs').select().eq('id', widget.jobId).single();
      var name = _workerName;
      if (job['worker_id'] != null) {
        final w = await supabase.from('workers').select('name').eq('id', job['worker_id']).single();
        name = w['name'] ?? name;
      }
      final data = await supabase
          .from('messages')
          .select()
          .eq('job_id', widget.jobId)
          .order('sent_at', ascending: true);
      if (!mounted) return;
      setState(() {
        _workerName = name;
        _msgs = List<Map<String, dynamic>>.from(data);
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

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    final uid = supabase.auth.currentUser?.id;
    if (text.isEmpty || uid == null) return;
    setState(() => _sending = true);
    try {
      await supabase.from('messages').insert({
        'job_id': widget.jobId,
        'sender_id': uid,
        'body': text,
      });
      _ctrl.clear();
      await _load();
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
    if (mounted) setState(() => _sending = false);
  }

  String _time(dynamic v) {
    if (v == null) return '';
    try {
      var s = v.toString();
      final hasZone = s.endsWith('Z') || s.contains('+');
      if (!hasZone) s = '${s}Z';
      final t = DateTime.parse(s).toLocal();
      return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = supabase.auth.currentUser?.id;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        leading: const BackButton(color: AppColors.charcoal),
        title: Text(_workerName, style: const TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 15)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_error != null) Text('Error: $_error', style: const TextStyle(color: Colors.red, fontSize: 12)),
                Expanded(child: _list(uid)),
                _inputBar(),
              ],
            ),
    );
  }

  Widget _list(String? uid) {
    if (_msgs.isEmpty) return const Center(child: Text('No messages yet. Say hello!'));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: _msgs
          .map((m) => _bubble(m['body']?.toString() ?? '', _time(m['sent_at']), m['sender_id'] == uid))
          .toList(),
    );
  }

  Widget _inputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _sending ? null : _send,
            icon: const Icon(Icons.send, color: AppColors.gold),
            style: IconButton.styleFrom(backgroundColor: AppColors.navy),
          ),
        ],
      ),
    );
  }

  Widget _bubble(String text, String time, bool mine) {
    final bg = mine ? AppColors.gold : Colors.white;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(text, style: const TextStyle(fontSize: 13, color: AppColors.charcoal)),
            Text(time, style: const TextStyle(fontSize: 9.5, color: AppColors.grey)),
          ],
        ),
      ),
    );
  }
}
