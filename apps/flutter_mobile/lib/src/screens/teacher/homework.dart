import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class TeacherHomeworkScreen extends StatelessWidget {
  const TeacherHomeworkScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Homework',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Homework Tasks',
          endpoint: '/teacher-content/homework',
          icon: Icons.menu_book_outlined,
        ),
      ],
    );
  }
}
