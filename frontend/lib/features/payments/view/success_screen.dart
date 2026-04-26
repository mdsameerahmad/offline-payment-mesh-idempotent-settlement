import 'package:flutter/material.dart';

import '../../../shared/components/app_buttons.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = (ModalRoute.of(context)?.settings.arguments ?? {})
        as Map<dynamic, dynamic>;
    final flush = (args['flush'] ?? <String, dynamic>{}) as Map<dynamic, dynamic>;
    final uploads = flush['uploadsAttempted'] ?? 0;
    final List<dynamic> results = flush['results'] as List<dynamic>? ?? [];
    final String outcome = results.isEmpty
        ? 'PENDING'
        : (results.first as Map<dynamic, dynamic>)['outcome'] as String? ?? 'PENDING';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Spacer(),
              const Icon(Icons.check_circle, size: 88, color: Colors.green),
              const SizedBox(height: 12),
              Text(
                'Payment Sent',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text('State: $outcome | uploads: $uploads'),
              const Spacer(),
              PrimaryButton(
                label: 'Done',
                onPressed: () =>
                    Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false),
                icon: Icons.done_rounded,
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'Share',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Share receipt coming soon')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
