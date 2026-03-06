import 'package:flutter/material.dart';

import '../../navigation/screen_factory.dart';
import '../../state/auth_controller.dart';

class StudentQuizQuestionScreen extends StatefulWidget {
  const StudentQuizQuestionScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  State<StudentQuizQuestionScreen> createState() => _StudentQuizQuestionScreenState();
}

class _StudentQuizQuestionScreenState extends State<StudentQuizQuestionScreen> {
  int _selected = -1;

  @override
  Widget build(BuildContext context) {
    final options = ['Option A', 'Option A', 'Option A', 'Option A'];
    return Scaffold(
      appBar: AppBar(title: const Text('ASK QUESTION')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('This is Quiz Random QuestionQ', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ...List.generate(
              options.length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: _selected == index ? const Color(0xFFE5ECFF) : null,
                    minimumSize: const Size(double.infinity, 44),
                  ),
                  onPressed: () => setState(() => _selected = index),
                  child: Text(options[index]),
                ),
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () => ScreenFactory.open(context, widget.auth, '/student/quiz-score'),
              child: const Text('Submit'),
            )
          ],
        ),
      ),
    );
  }
}
