import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class TeacherAttendanceScreen extends StatelessWidget {
  const TeacherAttendanceScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Attendance',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Attendance Records',
          endpoint: '/attendance/teacher/records',
          icon: Icons.how_to_reg_rounded,
          emptyText: 'No attendance records yet.',
        ),
      ],
    );
  }
}
