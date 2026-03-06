import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class GuestDashboardScreen extends StatelessWidget {
  const GuestDashboardScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Guest Dashboard',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Children Summary',
          endpoint: '/pocket-money/parent-summary',
          icon: Icons.savings_outlined,
        ),
      ],
    );
  }
}
