import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class StudentLearningPathScreen extends StatefulWidget {
  const StudentLearningPathScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<StudentLearningPathScreen> createState() => _StudentLearningPathScreenState();
}

class _StudentLearningPathScreenState extends State<StudentLearningPathScreen> {
  bool _loading = true;
  String _error = '';
  List<Map<String, dynamic>> _steps = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final data = await widget.auth.api.get('/page-data/student-learning-path');
      final list = data is Map && data['learningSteps'] is List ? data['learningSteps'] as List : const [];
      _steps = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
    } catch (error) {
      _error = '$error';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(title: const Text('How to learn'), backgroundColor: const Color(0xFF1E293B)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_loading) const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
            if (!_loading && _error.isNotEmpty)
              Card(
                color: const Color(0xFF7F1D1D),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_error, style: const TextStyle(color: Colors.white)),
                ),
              ),
            ..._steps.map(
              (step) => Card(
                color: const Color(0xFF1E293B),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF3B82F6),
                        child: Text('${step['id'] ?? ''}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${step['title'] ?? ''}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text('${step['description'] ?? ''}', style: const TextStyle(color: Color(0xFF94A3B8))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: () {}, child: const Text('Start Learn')),
          ],
        ),
      ),
    );
  }
}
