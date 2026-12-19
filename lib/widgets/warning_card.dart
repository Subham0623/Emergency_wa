import 'package:flutter/material.dart';
import '../models/warning.dart';
import '../theme.dart';

class WarningCard extends StatelessWidget {
  final Warning warning;
  final VoidCallback onTap;

  const WarningCard({super.key, required this.warning, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: warning.level.color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  warning.level.label,
                  style: TextStyle(
                    color: warning.level.textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                warning.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepTeal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Do this: ${warning.doThis}',
                style: const TextStyle(color: AppColors.slate),
              ),
              const SizedBox(height: 6),
              Text(
                warning.lastUpdated,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.grayGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}