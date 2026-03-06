import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class GuestReportsScreen extends StatelessWidget {
  const GuestReportsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Reports',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Monthly Reports',
          endpoint: '/pocket-money/parent-reports?period=month',
          icon: Icons.assessment_outlined,
        ),
      ],
    );
  }
}
