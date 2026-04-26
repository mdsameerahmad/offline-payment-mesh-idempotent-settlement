import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.type});

  final String label;
  final StatusChipType type;

  @override
  Widget build(BuildContext context) {
    final Color color = switch (type) {
      StatusChipType.success => AppTheme.success,
      StatusChipType.error => AppTheme.error,
      StatusChipType.pending => AppTheme.primary,
    };

    return Chip(
      label: Text(label),
      side: BorderSide.none,
      backgroundColor: color.withValues(alpha: 0.15),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
    );
  }
}

enum StatusChipType { success, error, pending }
