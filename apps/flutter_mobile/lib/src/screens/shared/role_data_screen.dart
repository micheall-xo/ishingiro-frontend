import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class RoleSectionConfig {
  const RoleSectionConfig({
    required this.title,
    required this.endpoint,
    this.icon = Icons.view_list_rounded,
    this.emptyText = 'No records found.',
  });

  final String title;
  final String endpoint;
  final IconData icon;
  final String emptyText;
}

class RoleDataScreen extends StatefulWidget {
  const RoleDataScreen({
    super.key,
    required this.title,
    required this.auth,
    required this.sections,
  });

  final String title;
  final AuthController auth;
  final List<RoleSectionConfig> sections;

  @override
  State<RoleDataScreen> createState() => _RoleDataScreenState();
}

class _RoleDataScreenState extends State<RoleDataScreen> {
  bool _loading = true;
  String _error = '';
  final Map<String, dynamic> _dataByEndpoint = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
      _dataByEndpoint.clear();
    });
    try {
      for (final section in widget.sections) {
        _dataByEndpoint[section.endpoint] = await widget.auth.api.get(section.endpoint);
      }
    } catch (error) {
      _error = '$error';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (!_loading && _error.isNotEmpty)
              Card(
                color: const Color(0xFFFEF2F2),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_error, style: const TextStyle(color: Color(0xFF991B1B))),
                ),
              ),
            if (!_loading && _error.isEmpty)
              ...widget.sections.map((section) {
                final value = _dataByEndpoint[section.endpoint];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SectionCard(
                    title: section.title,
                    icon: section.icon,
                    emptyText: section.emptyText,
                    value: value,
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.emptyText,
    required this.value,
  });

  final String title;
  final IconData icon;
  final String emptyText;
  final dynamic value;

  @override
  Widget build(BuildContext context) {
    final records = _toRecords(value);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF2563EB)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${records.length}',
                    style: const TextStyle(
                      color: Color(0xFF3730A3),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              Text(emptyText, style: const TextStyle(color: Color(0xFF64748B)))
            else
              ...records.take(20).map((item) => _RecordTile(data: item)),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _toRecords(dynamic source) {
    if (source is List) {
      return source.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    if (source is Map<String, dynamic>) {
      if (source['items'] is List) {
        final list = source['items'] as List;
        return list.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
      }
      return [source];
    }
    return const [];
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final title = _pick(data, const ['title', 'name', 'fullName', 'username', 'subject', 'className']);
    final subtitle = _pick(data, const ['description', 'message', 'email', 'role', 'status', 'body']);
    final chips = data.entries
        .where((e) => !const {
              'title',
              'name',
              'fullName',
              'username',
              'subject',
              'className',
              'description',
              'message',
              'email',
              'role',
              'status',
              'body'
            }.contains(e.key))
        .take(3)
        .toList();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFFF8FAFC),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.isEmpty ? 'Record' : title,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: Color(0xFF475569))),
          ],
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: chips
                  .map((e) => Chip(
                        label: Text('${e.key}: ${_short('${e.value}')}', style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            )
          ],
        ],
      ),
    );
  }

  String _pick(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && '$value'.trim().isNotEmpty) return '$value';
    }
    return '';
  }

  String _short(String value) => value.length <= 44 ? value : '${value.substring(0, 44)}...';
}
