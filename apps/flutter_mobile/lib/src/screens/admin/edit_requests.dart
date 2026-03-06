import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminEditRequestsScreen extends StatelessWidget {
  const AdminEditRequestsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Edit Requests',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Pending Requests',
          endpoint: '/admin/profile-edit-requests?status=pending',
          icon: Icons.pending_actions_outlined,
        ),
      ],
    );
  }
}
