import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<Map<String, dynamic>> _conversations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('Not logged in');

      final jobs = await supabase
          .from('jobs')
          .select()
          .eq('customer_id', userId)
          .not('worker_id', 'is', null)
          .order('requested_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _conversations = List<Map<String, dynamic>>.from(jobs);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        title: const Text('Messages', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w700, fontSize: 17)),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _conversations.isEmpty
                  ? const Center(child: Text('No conversations yet.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _conversations.length,
                      itemBuilder: (context, i) => _row(_conversations[i]),
                    ),
    );
  }

  Widget _row(Map<String, dynamic> job) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ChatScreen(jobId: job['id'] as String)),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const CircleAvatar(radius: 24, child: Icon(Icons.person)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job['description']?.toString().split(' - ').first ?? 'Job',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.charcoal),
                    ),
                    const SizedBox(height: 2),
                    Text(job['status'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
