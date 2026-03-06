import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class StudentPlansScreen extends StatefulWidget {
  const StudentPlansScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<StudentPlansScreen> createState() => _StudentPlansScreenState();
}

class _StudentPlansScreenState extends State<StudentPlansScreen> {
  final TextEditingController _newTaskCtrl = TextEditingController();
  List<Map<String, dynamic>> _tasks = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _newTaskCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await widget.auth.api.get('/page-data/student-plans');
      final list = data is Map && data['tasks'] is List ? data['tasks'] as List : const [];
      setState(() {
        _tasks = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
      });
    } catch (_) {}
  }

  void _toggle(String id) {
    setState(() {
      _tasks = _tasks.map((t) => '${t['id']}' == id ? {...t, 'done': !(t['done'] == true)} : t).toList();
    });
  }

  void _add() {
    final text = _newTaskCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _tasks.add({'id': DateTime.now().millisecondsSinceEpoch.toString(), 'text': text, 'time': '00:00', 'done': false});
      _newTaskCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Plans')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                final done = task['done'] == true;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Checkbox(value: done, onChanged: (_) => _toggle('${task['id']}')),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${task['text'] ?? ''}', style: TextStyle(decoration: done ? TextDecoration.lineThrough : null)),
                            Text('${task['time'] ?? ''}', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE5E7EB)))),
            child: Column(
              children: [
                TextField(controller: _newTaskCtrl, decoration: const InputDecoration(labelText: 'Add new task...')),
                const SizedBox(height: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          )
        ],
      ),
    );
  }
}
