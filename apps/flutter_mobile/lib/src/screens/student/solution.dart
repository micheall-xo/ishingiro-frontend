import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class StudentSolutionScreen extends StatefulWidget {
  const StudentSolutionScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<StudentSolutionScreen> createState() => _StudentSolutionScreenState();
}

class _StudentSolutionScreenState extends State<StudentSolutionScreen> {
  bool _loading = true;
  String _query = '';
  String _subject = 'all';
  List<Map<String, dynamic>> _solutions = [];
  List<Map<String, dynamic>> _subjects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await widget.auth.api.get('/page-data/student-solution');
      final s = data is Map && data['solutions'] is List ? data['solutions'] as List : const [];
      final subs = data is Map && data['subjects'] is List ? data['subjects'] as List : const [];
      setState(() {
        _solutions = s.map((e) => (e as Map).cast<String, dynamic>()).toList();
        _subjects = subs.map((e) => (e as Map).cast<String, dynamic>()).toList();
      });
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _solutions.where((sol) {
      final title = '${sol['title'] ?? ''}'.toLowerCase();
      final desc = '${sol['description'] ?? ''}'.toLowerCase();
      final q = _query.toLowerCase();
      final okSearch = title.contains(q) || desc.contains(q);
      final okSub = _subject == 'all' || '${sol['subject'] ?? ''}' == _subject;
      return okSearch && okSub;
    }).toList();

    final totalDownloads = _solutions.fold<int>(0, (sum, item) => sum + ((item['downloads'] as num?)?.toInt() ?? 0));
    final avgRating = _solutions.isEmpty ? 0 : _solutions.fold<num>(0, (sum, s) => sum + ((s['rating'] as num?) ?? 0)) / _solutions.length;

    return Scaffold(
      appBar: AppBar(title: const Text('?? Study Solutions')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(decoration: const InputDecoration(labelText: 'Search solutions...'), onChanged: (v) => setState(() => _query = v)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _subjects
                    .map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          selected: _subject == '${s['id']}',
                          label: Text('${s['icon'] ?? ''} ${s['label'] ?? s['id']}'),
                          onSelected: (_) => setState(() => _subject = '${s['id']}'),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _Info(label: 'Solutions', value: '${_solutions.length}', icon: '??')),
                const SizedBox(width: 8),
                Expanded(child: _Info(label: 'Downloads', value: '$totalDownloads', icon: '??')),
                const SizedBox(width: 8),
                Expanded(child: _Info(label: 'Avg Rating', value: avgRating.toStringAsFixed(1), icon: '?')),
              ],
            ),
            const SizedBox(height: 10),
            if (_loading) const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
            ...filtered.map(
              (sol) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('${sol['icon'] ?? '??'}', style: const TextStyle(fontSize: 26)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('${sol['title'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                Text('${sol['chapter'] ?? ''}', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                              ]),
                            ),
                            Text('? ${sol['rating'] ?? '-'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('${sol['description'] ?? ''}', style: const TextStyle(color: Color(0xFF64748B))),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: ((sol['topics'] as List?) ?? const []).map((t) => Chip(label: Text('$t'))).toList(),
                        ),
                        const SizedBox(height: 8),
                        Text('Difficulty: ${sol['difficulty'] ?? '-'} | Downloads: ${sol['downloads'] ?? 0} | File: ${sol['fileSize'] ?? '-'}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                        const SizedBox(height: 8),
                        Row(children: [
                          FilledButton(onPressed: () {}, child: const Text('?? Download')),
                          const SizedBox(width: 8),
                          OutlinedButton(onPressed: () {}, child: const Text('??? Preview')),
                        ])
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Text(icon),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }
}
