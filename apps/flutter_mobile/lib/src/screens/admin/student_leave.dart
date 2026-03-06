import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminStudentLeaveScreen extends StatelessWidget {
  const AdminStudentLeaveScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Student Leave',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Leave Requests',
          endpoint: '/attendance/leaves',
          icon: Icons.time_to_leave_outlined,
        ),
        RoleSectionConfig(
          title: 'School Options',
          endpoint: '/admin/options',
          icon: Icons.settings_suggest_outlined,
        ),
      ],
    );
  }
}
