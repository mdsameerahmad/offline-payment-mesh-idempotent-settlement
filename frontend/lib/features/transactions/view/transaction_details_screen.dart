import 'package:flutter/material.dart';

import '../../../data/models/transaction_model.dart';
import '../../../shared/components/app_chips.dart';
import '../../../shared/components/mesh_app_bar.dart';

class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = ModalRoute.of(context)?.settings.arguments as TransactionModel?;
    final packetHash = tx?.packetHash ?? 'N/A';

    return Scaffold(
      appBar: const MeshAppBar(title: 'Transaction Details', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(
                'Rs ${tx?.amount.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
              ),
              subtitle: Text(tx?.receiverVpa ?? 'Unknown receiver'),
            ),
          ),
          const SizedBox(height: 8),
          StatusChip(
            label: (tx?.status.name ?? 'unknown').toLowerCase(),
            type: tx?.status == TransactionStatus.settled
                ? StatusChipType.success
                : StatusChipType.pending,
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sender: ${tx?.senderVpa ?? 'N/A'}'),
                  const SizedBox(height: 4),
                  Text('Receiver: ${tx?.receiverVpa ?? 'N/A'}'),
                  const SizedBox(height: 4),
                  Text('Time: ${tx?.settledAt?.toLocal() ?? 'N/A'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ExpansionTile(
            title: const Text('Technical'),
            children: [
              ListTile(title: Text('Hop Count: ${tx?.hopCount ?? 0}')),
              ListTile(title: Text('Bridge Node: ${tx?.bridgeNodeId ?? 'N/A'}')),
            ],
          ),
          const SizedBox(height: 10),
          Text('Packet Hash: ${packetHash.length > 24 ? packetHash.substring(0, 24) : packetHash}'),
        ],
      ),
    );
  }
}
