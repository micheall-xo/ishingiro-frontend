import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';

class StudentQuizScoreScreen extends StatelessWidget {
  const StudentQuizScoreScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ASK QUESTION')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Score', style: TextStyle(fontSize: 18)),
            SizedBox(height: 20),
            Text('Score: 4'),
            Text('Total: 5'),
          ],
        ),
      ),
    );
  }
}
