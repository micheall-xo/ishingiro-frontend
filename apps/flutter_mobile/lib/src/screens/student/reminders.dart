import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class StudentRemindersScreen extends StatefulWidget {
  const StudentRemindersScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<StudentRemindersScreen> createState() => _StudentRemindersScreenState();
}

class _StudentRemindersScreenState extends State<StudentRemindersScreen> {
  final TextEditingController _newReminderCtrl = TextEditingController();
  String _priority = 'medium';
  List<Map<String, dynamic>> _reminders = [];

  static const _colors = {'high': Color(0xFFEF4444), 'medium': Color(0xFFF59E0B), 'low': Color(0xFF10B981)};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _newReminderCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await widget.auth.api.get('/page-data/student-reminders');
      final list = data is Map && data['reminders'] is List ? data['reminders'] as List : const [];
      setState(() {
        _reminders = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
      });
    } catch (_) {}
  }

  void _toggle(String id) {
    setState(() {
      _reminders = _reminders.map((r) => '${r['id']}' == id ? {...r, 'done': !(r['done'] == true)} : r).toList();
    });
  }

  void _add() {
    final text = _newReminderCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _reminders.add({'id': DateTime.now().millisecondsSinceEpoch.toString(), 'text': text, 'time': '00:00', 'priority': _priority, 'done': false});
      _newReminderCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Reminder with Priority levels')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reminders.length,
              itemBuilder: (context, index) {
                final r = _reminders[index];
                final done = r['done'] == true;
                final color = _colors['${r['priority']}'] ?? const Color(0xFFF59E0B);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                      const SizedBox(width: 10),
                      Checkbox(value: done, onChanged: (_) => _toggle('${r['id']}')),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${r['text']}', style: TextStyle(decoration: done ? TextDecoration.lineThrough : null)),
                            Text('${r['time']}', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                          ],
                        ),
                      )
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
                TextField(controller: _newReminderCtrl, decoration: const InputDecoration(labelText: 'Add new reminder...')),
                const SizedBox(height: 8),
                Row(
                  children: _colors.entries
                      .map(
                        (e) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: ChoiceChip(
                              selected: _priority == e.key,
                              label: Text(e.key[0].toUpperCase() + e.key.substring(1)),
                              onSelected: (_) => setState(() => _priority = e.key),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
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
