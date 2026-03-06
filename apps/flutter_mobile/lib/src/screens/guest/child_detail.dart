import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class GuestChildDetailScreen extends StatelessWidget {
  const GuestChildDetailScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Child Details',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Children Information',
          endpoint: '/students/parent/children',
          icon: Icons.badge_outlined,
        ),
      ],
    );
  }
}
