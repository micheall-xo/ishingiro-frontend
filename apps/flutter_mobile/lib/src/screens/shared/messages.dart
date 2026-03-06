import 'dart:async';

import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class SharedMessagesScreen extends StatefulWidget {
  const SharedMessagesScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<SharedMessagesScreen> createState() => _SharedMessagesScreenState();
}

class _SharedMessagesScreenState extends State<SharedMessagesScreen> {
  bool _loading = true;
  String _error = '';
  List<Map<String, dynamic>> _contacts = [];
  List<Map<String, dynamic>> _conversations = [];
  List<Map<String, dynamic>> _thread = [];

  String _search = '';
  Map<String, dynamic>? _selectedUser;
  final TextEditingController _draftCtrl = TextEditingController();
  bool _sending = false;
  bool _showAllContacts = false;
  bool _showAllConversations = false;

  Timer? _conversationPoll;
  Timer? _threadPoll;

  String get _selfId => widget.auth.user?.id ?? '';

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _conversationPoll = Timer.periodic(const Duration(seconds: 2), (_) {
      _loadConversations(silent: true);
    });
  }

  @override
  void dispose() {
    _conversationPoll?.cancel();
    _threadPoll?.cancel();
    _draftCtrl.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      await Future.wait([_loadContacts(silent: true), _loadConversations(silent: true)]);
    } catch (error) {
      _error = '$error';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadContacts({bool silent = false}) async {
    try {
      final data = await widget.auth.api.get('/messages/contacts');
      final list = data is List ? data : const [];
      if (mounted) {
        setState(() {
          _contacts = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
        });
      }
    } catch (error) {
      if (!silent && mounted) setState(() => _error = '$error');
    }
  }

  Future<void> _loadConversations({bool silent = false}) async {
    try {
      final data = await widget.auth.api.get('/messages/conversations');
      final list = data is List ? data : const [];
      if (mounted) {
        setState(() {
          _conversations = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
        });
      }
    } catch (error) {
      if (!silent && mounted) setState(() => _error = '$error');
    }
  }

  Future<void> _openThread(Map<String, dynamic> user) async {
    _threadPoll?.cancel();
    setState(() {
      _selectedUser = user;
      _thread = [];
    });
    await _loadThread(user['id']);
    _threadPoll = Timer.periodic(const Duration(seconds: 1), (_) {
      _loadThread(user['id'], silent: true);
    });
  }

  Future<void> _loadThread(dynamic userId, {bool silent = false}) async {
    if (userId == null || '$userId'.isEmpty) return;
    try {
      final data = await widget.auth.api.get('/messages/with/$userId');
      final list = data is List ? data : const [];
      if (mounted) {
        setState(() {
          _thread = list.map((e) => (e as Map).cast<String, dynamic>()).toList();
        });
      }
    } catch (error) {
      if (!silent && mounted) setState(() => _error = '$error');
    }
  }

  Future<void> _send() async {
    final selected = _selectedUser;
    final body = _draftCtrl.text.trim();
    if (selected == null || body.isEmpty) return;
    setState(() => _sending = true);
    try {
      await widget.auth.api.post('/messages/send', body: {
        'receiverId': '${selected['id']}',
        'body': body,
      });
      _draftCtrl.clear();
      await _loadThread(selected['id']);
      await _loadConversations(silent: true);
    } catch (error) {
      _snack('Send failed: $error');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _toTime(dynamic value) {
    final dt = DateTime.tryParse('$value');
    if (dt == null) return '';
    final local = dt.toLocal();
    final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final m = local.minute.toString().padLeft(2, '0');
    final suffix = local.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $suffix';
  }

  bool _isMine(Map<String, dynamic> message) {
    final sender = message['sender'];
    if (sender is Map) return '${sender['_id'] ?? ''}' == _selfId;
    return '$sender' == _selfId;
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final filteredContacts = _contacts.where((c) {
      final q = _search.toLowerCase();
      if (q.isEmpty) return true;
      return '${c['fullName'] ?? ''}'.toLowerCase().contains(q);
    }).toList();

    final visibleContacts = _showAllContacts ? filteredContacts : filteredContacts.take(6).toList();
    final visibleConversations = _showAllConversations ? _conversations : _conversations.take(8).toList();

    if (_selectedUser != null) {
      final selected = _selectedUser!;
      return Scaffold(
        backgroundColor: const Color(0xFFF2F6FF),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F172A),
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              _threadPoll?.cancel();
              setState(() => _selectedUser = null);
            },
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${selected['fullName'] ?? ''}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              Text('${selected['role'] ?? 'CONTACT'}', style: const TextStyle(fontSize: 11, color: Color(0xFFD1D5DB))),
            ],
          ),
          actions: [
            TextButton(onPressed: () => _snack('Audio call available on mobile device builds.'), child: const Text('Audio')),
            TextButton(onPressed: () => _snack('Video call link flow can be wired next.'), child: const Text('Video')),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: _thread.length,
                itemBuilder: (context, index) {
                  final msg = _thread[index];
                  final mine = _isMine(msg);
                  return Align(
                    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: mine ? const Color(0xFF2563EB) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: mine ? null : Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${msg['body'] ?? ''}',
                            style: TextStyle(color: mine ? Colors.white : const Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _toTime(msg['createdAt']),
                            style: TextStyle(
                              fontSize: 10,
                              color: mine ? const Color(0xFFE2E8F0) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _draftCtrl,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(hintText: 'Type a message...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _sending ? null : _send, child: Text(_sending ? '...' : 'Send')),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F6FF),
      appBar: AppBar(title: const Text('Messages')),
      body: RefreshIndicator(
        onRefresh: _bootstrap,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Container(
              decoration: BoxDecoration(color: const Color(0xFF1D4ED8), borderRadius: BorderRadius.circular(18)),
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                Text('Messages', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                SizedBox(height: 6),
                Text('Secure gateway communication stored in the school database',
                    style: TextStyle(color: Color(0xEBFFFFFF), fontSize: 13)),
              ]),
            ),
            const SizedBox(height: 12),
            if (_loading) const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())),
            if (!_loading && _error.isNotEmpty)
              Card(
                color: const Color(0xFFFEF2F2),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_error, style: const TextStyle(color: Color(0xFF991B1B))),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Contacts', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        if (filteredContacts.length > 6)
                          TextButton(
                            onPressed: () => setState(() => _showAllContacts = !_showAllContacts),
                            child: Text(_showAllContacts ? 'Show less' : 'Show all'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      decoration: const InputDecoration(labelText: 'Search contacts...'),
                      onChanged: (value) => setState(() => _search = value),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: visibleContacts
                            .map(
                              (contact) => Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFC7D2FE)),
                                ),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 17,
                                      backgroundColor: const Color(0xFFCBD5E1),
                                      child: Text(
                                        _initials('${contact['fullName'] ?? ''}'),
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      width: 110,
                                      child: Text(
                                        '${contact['fullName'] ?? ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    Text('${contact['role'] ?? ''}', style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                                    const SizedBox(height: 5),
                                    FilledButton(
                                      onPressed: () => _openThread({
                                        'id': contact['id'],
                                        'fullName': contact['fullName'],
                                        'role': contact['role'],
                                        'profilePicture': contact['profilePicture'] ?? '',
                                      }),
                                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2)),
                                      child: const Text('Chat', style: TextStyle(fontSize: 11)),
                                    )
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    if (visibleContacts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('No contacts found.', style: TextStyle(color: Color(0xFF64748B))),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Conversations', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        if (_conversations.length > 8)
                          TextButton(
                            onPressed: () => setState(() => _showAllConversations = !_showAllConversations),
                            child: Text(_showAllConversations ? 'Show less' : 'Show all'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...visibleConversations.map(
                      (conv) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () => _openThread({
                            'id': conv['userId'],
                            'fullName': conv['fullName'],
                            'role': conv['role'],
                            'profilePicture': conv['profilePicture'] ?? '',
                          }),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 15,
                                      backgroundColor: const Color(0xFFCBD5E1),
                                      child: Text(
                                        _initials('${conv['fullName'] ?? ''}'),
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${conv['fullName'] ?? ''}',
                                        style: const TextStyle(fontWeight: FontWeight.w800),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(_toTime(conv['updatedAt']), style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${conv['lastMessage'] ?? ''}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Color(0xFF334155)),
                                      ),
                                    ),
                                    if (((conv['unreadCount'] as num?)?.toInt() ?? 0) > 0)
                                      Container(
                                        margin: const EdgeInsets.only(left: 8),
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                        decoration: BoxDecoration(color: const Color(0xFF1D4ED8), borderRadius: BorderRadius.circular(10)),
                                        child: Text('${conv['unreadCount']}',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
                                      ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (visibleConversations.isEmpty)
                      const Text('No conversations yet.', style: TextStyle(color: Color(0xFF64748B))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
