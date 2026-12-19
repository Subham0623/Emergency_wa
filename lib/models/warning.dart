import 'package:flutter/material.dart';

import '../theme.dart';

enum WarningLevel { advice, watchAndAct, emergency }

extension WarningLevelX on WarningLevel {
  String get label {
    switch (this) {
      case WarningLevel.advice:
        return 'Advice';
      case WarningLevel.watchAndAct:
        return 'Watch and Act';
      case WarningLevel.emergency:
        return 'Emergency Warning';
    }
  }

  Color get color {
    switch (this) {
      case WarningLevel.advice:
        return AppColors.yellow;
      case WarningLevel.watchAndAct:
        return AppColors.orange;
      case WarningLevel.emergency:
        return AppColors.red;
    }
  }

  Color get textColor =>
      this == WarningLevel.advice ? AppColors.deepTeal : Colors.white;
}

class Warning {
  final String id;
  final String title;
  final WarningLevel level;
  final String area;
  final String source;
  final String lastUpdated;
  final String doThis;
  final String whatToDo;

  // Marker position on the sample map (0.0 to 1.0)
  final double mapX;
  final double mapY;

  const Warning({
    required this.id,
    required this.title,
    required this.level,
    required this.area,
    required this.source,
    required this.lastUpdated,
    required this.doThis,
    required this.whatToDo,
    required this.mapX,
    required this.mapY,
  });
}
