import 'package:flutter/material.dart';

import '../../navigation/screen_factory.dart';
import '../../state/auth_controller.dart';

class StudentQuizScreen extends StatelessWidget {
  const StudentQuizScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QUIZ')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topLeft,
          child: FilledButton(
            onPressed: () => ScreenFactory.open(context, auth, '/student/quiz-start'),
            child: const Text('Start'),
          ),
        ),
      ),
    );
  }
}
