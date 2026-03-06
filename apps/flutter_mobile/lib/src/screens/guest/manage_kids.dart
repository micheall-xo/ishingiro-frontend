import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class GuestManageKidsScreen extends StatelessWidget {
  const GuestManageKidsScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Manage Kids',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Linked Children',
          endpoint: '/students/parent/children',
          icon: Icons.child_care_outlined,
        ),
        RoleSectionConfig(
          title: 'Pocket Money',
          endpoint: '/pocket-money/parent-summary',
          icon: Icons.account_balance_wallet_outlined,
        ),
      ],
    );
  }
}
