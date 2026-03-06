import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../teacher/results.dart';

class StudentResultsScreen extends StatelessWidget {
  const StudentResultsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return TeacherResultsScreen(auth: auth);
  }
}
