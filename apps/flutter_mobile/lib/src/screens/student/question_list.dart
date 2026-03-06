import 'package:flutter/material.dart';

import '../../navigation/screen_factory.dart';
import '../../state/auth_controller.dart';

class StudentQuestionListScreen extends StatelessWidget {
  const StudentQuestionListScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QUESTION LIST')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ScreenFactory.open(context, auth, '/student/ask'),
        child: const Text('+', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _QuestionCard(),
          SizedBox(height: 12),
          _QuestionCard(),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Question', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('Lorem ipsum dolor sit amet, consectetur adipisicing elit...', style: TextStyle(color: Color(0xFF6B7280))),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFE5ECFF), borderRadius: BorderRadius.circular(6)),
              child: TextButton(onPressed: () {}, child: const Text('VIEW')),
            ),
          ),
        ]),
      ),
    );
  }
}
