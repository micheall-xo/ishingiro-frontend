import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import './role_data_screen.dart';

class SharedNotificationsScreen extends StatelessWidget {
  const SharedNotificationsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Notifications',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Recent Notifications',
          endpoint: '/notifications?limit=80',
          icon: Icons.notifications_active_outlined,
        ),
      ],
    );
  }
}
