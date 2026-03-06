import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminClassesScreen extends StatelessWidget {
  const AdminClassesScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Classes',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Classrooms',
          endpoint: '/admin/classes',
          icon: Icons.class_outlined,
        ),
        RoleSectionConfig(
          title: 'Class Options',
          endpoint: '/admin/options',
          icon: Icons.tune_outlined,
        ),
        RoleSectionConfig(
          title: 'Lessons',
          endpoint: '/admin/lessons',
          icon: Icons.auto_stories_outlined,
        ),
      ],
    );
  }
}
