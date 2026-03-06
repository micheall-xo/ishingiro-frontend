import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'My Profile',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Profile Details',
          endpoint: '/auth/profile',
          icon: Icons.account_circle_outlined,
        ),
      ],
    );
  }
}
