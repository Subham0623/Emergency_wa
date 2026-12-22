import 'package:flutter/material.dart';

import '../screens/emergency_call_screen.dart';
import '../theme.dart';

class Call000Button extends StatelessWidget {
  const Call000Button({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const Key('call-000-button'),
      width: 112,
      height: 44,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const EmergencyCallScreen()),
        ),
        icon: const Icon(Icons.call, size: 18),
        label: const Text(
          'Call 000',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
