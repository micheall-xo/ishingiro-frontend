import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminAssignmentsScreen extends StatelessWidget {
  const AdminAssignmentsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Assignments',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Assignment Options',
          endpoint: '/admin/options',
          icon: Icons.assignment_outlined,
        ),
      ],
    );
  }
}
