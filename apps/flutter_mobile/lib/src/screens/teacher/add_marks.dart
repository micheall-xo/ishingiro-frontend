import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class TeacherAddMarksScreen extends StatelessWidget {
  const TeacherAddMarksScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Add Marks',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Result Records',
          endpoint: '/teacher-content/results',
          icon: Icons.fact_check_outlined,
          emptyText: 'No result records available yet.',
        ),
      ],
    );
  }
}
