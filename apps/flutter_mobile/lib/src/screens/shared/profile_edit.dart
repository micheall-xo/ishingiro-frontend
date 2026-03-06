import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class SharedProfileEditScreen extends StatefulWidget {
  const SharedProfileEditScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<SharedProfileEditScreen> createState() => _SharedProfileEditScreenState();
}

class _SharedProfileEditScreenState extends State<SharedProfileEditScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final data = await widget.auth.api.get('/auth/profile');
      if (data is Map<String, dynamic>) {
        _firstName.text = '${data['firstName'] ?? ''}';
        _lastName.text = '${data['lastName'] ?? ''}';
        _phone.text = '${data['phoneNumber'] ?? ''}';
        _address.text = '${data['address'] ?? ''}';
      }
    } catch (error) {
      _error = '$error';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      await widget.auth.api.post(
        '/auth/profile-edit-request',
        body: {
          'firstName': _firstName.text.trim(),
          'lastName': _lastName.text.trim(),
          'phoneNumber': _phone.text.trim(),
          'address': _address.text.trim(),
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile edit request submitted for admin approval.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submit failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Edit')),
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
            if (!_loading && _error.isEmpty) ...[
              TextField(controller: _firstName, decoration: const InputDecoration(labelText: 'First Name')),
              const SizedBox(height: 10),
              TextField(controller: _lastName, decoration: const InputDecoration(labelText: 'Last Name')),
              const SizedBox(height: 10),
              TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone Number')),
              const SizedBox(height: 10),
              TextField(controller: _address, decoration: const InputDecoration(labelText: 'Address')),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Submit Request'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
