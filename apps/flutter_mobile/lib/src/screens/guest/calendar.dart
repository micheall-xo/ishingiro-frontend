import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/role_data_screen.dart';

class GuestCalendarScreen extends StatelessWidget {
  const GuestCalendarScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return RoleDataScreen(
      title: 'Calendar',
      auth: auth,
      sections: const [
        RoleSectionConfig(
          title: 'Upcoming Events',
          endpoint: '/notices?scope=events',
          icon: Icons.calendar_month_outlined,
          emptyText: 'No calendar events available.',
        ),
      ],
    );
  }
}
