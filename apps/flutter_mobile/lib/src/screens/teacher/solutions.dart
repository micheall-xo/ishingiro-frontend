import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class TeacherSolutionsScreen extends StatelessWidget {
  const TeacherSolutionsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Q&A Solutions',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Student Questions',
          endpoint: '/teacher-content/qa-posts',
          icon: Icons.quiz_outlined,
        ),
      ],
    );
  }
}
