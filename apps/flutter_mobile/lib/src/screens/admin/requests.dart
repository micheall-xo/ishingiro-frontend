import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Requests',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'All Requests',
          endpoint: '/admin/profile-edit-requests',
          icon: Icons.inbox_outlined,
        ),
      ],
    );
  }
}
