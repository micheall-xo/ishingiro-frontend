import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Dashboard',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'School Analytics',
          endpoint: '/admin/dashboard',
          icon: Icons.dashboard_outlined,
        ),
      ],
    );
  }
}
