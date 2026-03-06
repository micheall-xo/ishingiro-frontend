import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import './role_data_screen.dart';

class SharedUserDetailScreen extends StatelessWidget {
  const SharedUserDetailScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'User Profile',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'My User Data',
          endpoint: '/auth/profile',
          icon: Icons.person_pin_outlined,
        ),
      ],
    );
  }
}
