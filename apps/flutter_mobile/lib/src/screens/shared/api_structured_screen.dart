import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class ApiStructuredScreen extends StatefulWidget {
  const ApiStructuredScreen({
    super.key,
    required this.title,
    required this.auth,
    this.endpoints = const [],
    this.description = '',
  });

  final String title;
  final AuthController auth;
  final List<String> endpoints;
  final String description;

  @override
  State<ApiStructuredScreen> createState() => _ApiStructuredScreenState();
}

class _ApiStructuredScreenState extends State<ApiStructuredScreen> {
  bool _loading = true;
  String _error = '';
  final Map<String, dynamic> _data = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
      _data.clear();
    });
    try {
      for (final endpoint in widget.endpoints) {
        final response = await widget.auth.api.get(endpoint);
        _data[endpoint] = response;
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
            if (widget.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(widget.description, style: const TextStyle(color: Color(0xFF475569))),
              ),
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
            if (!_loading && _error.isEmpty && widget.endpoints.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Screen scaffold ready. No endpoint configured for this page yet.'),
                ),
              ),
            ..._data.entries.map((entry) => _EndpointSection(endpoint: entry.key, value: entry.value)),
          ],
        ),
      ),
    );
  }
}

class _EndpointSection extends StatelessWidget {
  const _EndpointSection({required this.endpoint, required this.value});

  final String endpoint;
  final dynamic value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(endpoint, style: const TextStyle(color: Color(0xFF1D4ED8), fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              _StructuredValue(value: value),
            ],
          ),
        ),
      ),
    );
  }
}

class _StructuredValue extends StatelessWidget {
  const _StructuredValue({required this.value});

  final dynamic value;

  @override
  Widget build(BuildContext context) {
    if (value == null) {
      return const Text('No data');
    }
    if (value is List) {
      if (value.isEmpty) return const Text('No records found.');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${value.length} records', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          ...value.take(30).map((item) => _RecordCard(record: item)).toList(),
          if (value.length > 30)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text('Showing first 30 records.', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            ),
        ],
      );
    }
    if (value is Map) {
      final map = value.cast<dynamic, dynamic>();
      if (map.isEmpty) return const Text('No fields available.');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: map.entries.map((entry) {
          final key = '${entry.key}';
          final v = entry.value;
          if (v is List || v is Map) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(key, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF334155))),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _StructuredValue(value: v),
                  ),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Text(key, style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: Text('${v ?? '-'}', style: const TextStyle(color: Color(0xFF0F172A))),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }
    return Text('$value');
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record});

  final dynamic record;

  @override
  Widget build(BuildContext context) {
    if (record is Map) {
      final map = record.cast<dynamic, dynamic>();
      final title = map['title'] ?? map['name'] ?? map['fullName'] ?? map['username'] ?? map['id'] ?? 'Record';
      final subtitle = map['description'] ?? map['email'] ?? map['role'] ?? map['status'] ?? '';
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$title', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            if ('$subtitle'.trim().isNotEmpty) ...[
              const SizedBox(height: 2),
              Text('$subtitle', style: const TextStyle(color: Color(0xFF64748B))),
            ],
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: map.entries
                  .where((e) => !{'title', 'name', 'fullName', 'username', 'description', 'email', 'role', 'status'}.contains('${e.key}'))
                  .take(8)
                  .map((e) => Chip(label: Text('${e.key}: ${_short(e.value)}', style: const TextStyle(fontSize: 11))))
                  .toList(),
            )
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$record'),
    );
  }

  String _short(dynamic value) {
    final s = '$value';
    if (s.length <= 40) return s;
    return '${s.substring(0, 40)}...';
  }
}
