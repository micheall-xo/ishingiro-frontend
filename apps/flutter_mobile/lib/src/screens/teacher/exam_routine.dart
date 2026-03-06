import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class TeacherExamRoutineScreen extends StatelessWidget {
  const TeacherExamRoutineScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Exam Routine',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Exam Schedule',
          endpoint: '/teacher-content/exam-routine',
          icon: Icons.event_note_rounded,
        ),
        RoleSectionConfig(
          title: 'Exam Strategies',
          endpoint: '/teacher-content/exam-strategies',
          icon: Icons.psychology_alt_outlined,
        ),
      ],
    );
  }
}
