import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/profile_edit.dart';

class TeacherProfileEditScreen extends StatelessWidget {
  const TeacherProfileEditScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return SharedProfileEditScreen(auth: auth);
  }
}
