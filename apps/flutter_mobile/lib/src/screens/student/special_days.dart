import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class StudentSpecialDaysScreen extends StatefulWidget {
  const StudentSpecialDaysScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<StudentSpecialDaysScreen> createState() => _StudentSpecialDaysScreenState();
}

class _StudentSpecialDaysScreenState extends State<StudentSpecialDaysScreen> {
  List<Map<String, dynamic>> _events = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.auth.api.get('/page-data/student-special-days');
      final list = data is Map && data['specialEvents'] is List ? data['specialEvents'] as List : const [];
      setState(() {
        _events = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Don't miss the special days")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: _events
            .map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text('${event['icon'] ?? '??'}', style: const TextStyle(fontSize: 30)),
                        const SizedBox(height: 8),
                        Text('${event['title'] ?? ''}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        FilledButton(onPressed: () {}, child: const Text('Get Started')),
                      ],
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
