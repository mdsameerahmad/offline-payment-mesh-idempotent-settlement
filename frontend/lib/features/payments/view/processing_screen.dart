import 'package:flutter/material.dart';

import '../../../shared/components/app_loader.dart';
import '../../../shared/components/mesh_app_bar.dart';

class ProcessingScreen extends StatelessWidget {
  const ProcessingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (ModalRoute.of(context)?.settings.arguments ?? {})
        as Map<dynamic, dynamic>;
    final flush = (args['flush'] ?? <String, dynamic>{}) as Map<dynamic, dynamic>;
    final uploads = flush['uploadsAttempted'] ?? 0;

    return Scaffold(
      appBar: const MeshAppBar(title: 'Processing', showBack: true),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.hub_rounded, size: 72),
            const SizedBox(height: 12),
            const Text(
              'Broadcasting packet through nearby devices',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text('Bridge uploads attempted: $uploads'),
            const SizedBox(height: 18),
            const AppLoader(label: 'Hopping between mesh nodes...'),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                '/success',
                arguments: {'flush': flush},
              ),
              child: const Text('Simulate Success'),
            ),
          ],
        ),
      ),
    );
  }
}
