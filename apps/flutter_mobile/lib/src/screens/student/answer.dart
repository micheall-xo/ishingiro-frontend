import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class StudentAnswerScreen extends StatelessWidget {
  const StudentAnswerScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ANSWER')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Subject', style: TextStyle(color: Color(0xFF111827))),
          const SizedBox(height: 6),
          const Text('Question #1', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          const Text('The standard Lorem ipsum passage, "Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua"', style: TextStyle(color: Color(0xFF6B7280))),
          const SizedBox(height: 8),
          const Text('The standard Lorem ipsum passage, "Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua"', style: TextStyle(color: Color(0xFF6B7280))),
          const SizedBox(height: 8),
          const Text('The standard Lorem ipsum passage, "Lorem ipsum dolor sit amet, consectetur adipisicing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua"', style: TextStyle(color: Color(0xFF6B7280))),
          const SizedBox(height: 16),
          FilledButton(onPressed: () {}, child: const Text('Download Answer')),
        ],
      ),
    );
  }
}
