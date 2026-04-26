import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class DeviceCard extends StatelessWidget {
  const DeviceCard({
    super.key,
    required this.name,
    required this.status,
    required this.packets,
  });

  final String name;
  final String status;
  final int packets;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              status,
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            const Spacer(),
            Text('$packets packets', style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
