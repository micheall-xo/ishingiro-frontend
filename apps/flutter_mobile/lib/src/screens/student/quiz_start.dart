import 'package:flutter/material.dart';

import '../../navigation/screen_factory.dart';
import '../../state/auth_controller.dart';

class StudentQuizStartScreen extends StatelessWidget {
  const StudentQuizStartScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ASK QUESTION')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Start Quiz'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ScreenFactory.open(context, auth, '/student/quiz-question'),
              child: const Text('Start'),
            ),
          ],
        ),
      ),
    );
  }
}
