import 'package:flutter/material.dart';

import '../screens/emergency_call_screen.dart';
import '../theme.dart';

class Call000Button extends StatelessWidget {
  const Call000Button({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      backgroundColor: AppColors.red,
      foregroundColor: Colors.white,
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const EmergencyCallScreen()),
      ),
      icon: const Icon(Icons.call),
      label: const Text('Call 000'),
    );
  }
}
