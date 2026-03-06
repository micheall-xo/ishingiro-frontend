import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class AdminNoticesScreen extends StatelessWidget {
  const AdminNoticesScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Notices',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'School Notices',
          endpoint: '/admin/notices',
          icon: Icons.campaign_outlined,
        ),
      ],
    );
  }
}
