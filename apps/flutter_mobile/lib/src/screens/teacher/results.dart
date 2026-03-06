import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class TeacherResultsScreen extends StatelessWidget {
  const TeacherResultsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Results',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Result Sheets',
          endpoint: '/teacher-content/results',
          icon: Icons.bar_chart_rounded,
        ),
      ],
    );
  }
}
