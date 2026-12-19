import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/warning.dart';

class AppState extends ChangeNotifier {
  final List<Warning> warnings = List.of(sampleWarnings);
}
