import 'package:flutter/material.dart';

import '../models/warning.dart';
import '../theme.dart';
import '../widgets/call_000_button.dart';

class WarningDetailScreen extends StatelessWidget {
  final Warning warning;

  const WarningDetailScreen({super.key, required this.warning});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(warning.title)),
      floatingActionButton: const Call000Button(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: warning.level.color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              warning.level.label,
              style: TextStyle(
                color: warning.level.textColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(warning.area, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            warning.lastUpdated,
            style: const TextStyle(color: AppColors.slate),
          ),
          const SizedBox(height: 24),
          Text('What to do', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(warning.whatToDo),
          const SizedBox(height: 16),
          Text(
            'Source: ${warning.source}',
            style: const TextStyle(color: AppColors.slate),
          ),
        ],
      ),
    );
  }
}
