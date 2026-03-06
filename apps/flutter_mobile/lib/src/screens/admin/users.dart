import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Users',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'User Directory',
          endpoint: '/admin/users',
          icon: Icons.people_alt_outlined,
        ),
      ],
    );
  }
}
