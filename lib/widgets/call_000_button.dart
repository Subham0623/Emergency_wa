import 'package:flutter/material.dart';

import '../screens/emergency_call_screen.dart';
import '../theme.dart';

class Call000Button extends StatelessWidget {
  const Call000Button({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('call-000-button'),
      width: 132,
      height: 53.78,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EmergencyCallScreen()),
        ),
        icon: const Icon(Icons.call),
        label: const Text('Call 000'),
      ),
    );
  }
}
