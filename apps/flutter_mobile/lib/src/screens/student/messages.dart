import 'package:flutter/material.dart';

import '../../state/auth_controller.dart';
import '../shared/messages.dart';

class StudentMessagesScreen extends StatelessWidget {
  const StudentMessagesScreen({super.key, required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    return SharedMessagesScreen(auth: auth);
  }
}
