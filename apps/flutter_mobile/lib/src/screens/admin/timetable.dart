import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminTimetableScreen extends StatelessWidget {
  const AdminTimetableScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Timetable',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Current Timetable',
          endpoint: '/admin/timetable/current',
          icon: Icons.calendar_month_outlined,
        ),
        RoleSectionConfig(
          title: 'Timetable Options',
          endpoint: '/admin/options',
          icon: Icons.tune_outlined,
        ),
      ],
    );
  }
}
