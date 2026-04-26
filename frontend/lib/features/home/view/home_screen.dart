
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/components/app_cards.dart';
import '../../../shared/components/app_chips.dart';
import '../../../shared/components/mesh_app_bar.dart';
import '../bloc/home_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MeshAppBar(
        title: 'UPI Mesh Pay',
        actions: [
          IconButton(onPressed: null, icon: Icon(Icons.notifications_none)),
          SizedBox(width: 8),
          CircleAvatar(child: Icon(Icons.person, size: 18)),
          SizedBox(width: 12),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => context.read<HomeBloc>().add(RefreshHome()),
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            if (state.status == HomeStatus.loading && state.accounts.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == HomeStatus.error && state.accounts.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 120),
                  const Icon(Icons.error_outline_rounded, size: 36),
                  const SizedBox(height: 8),
                  Text(
                    'Failed to load backend data.\n${state.error}',
                    textAlign: TextAlign.center,
                  ),
                ],
              );
            }
            final account = state.accounts.isNotEmpty ? state.accounts.first : null;
            final transactions = state.transactions;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  account == null ? 'Hi, User' : 'Hi, ${account.holderName}',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                AccountCard(
                  balance: 'Rs ${account?.balance.toStringAsFixed(2) ?? '0.00'}',
                ),
                const SizedBox(height: 16),
                const Text(
                  'Quick Actions',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _quickAction(context, Icons.qr_code_scanner_rounded, 'Scan'),
                    _quickAction(context, Icons.send_rounded, 'Send'),
                    _quickAction(context, Icons.request_page_rounded, 'Request'),
                    _quickAction(context, Icons.hub_rounded, 'Mesh'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Transactions',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/history'),
                      child: const Text('View all'),
                    ),
                  ],
                ),
                if (transactions.isEmpty)
                  const Card(child: ListTile(title: Text('No transactions yet'))),
                ...transactions.take(3).map(
                      (tx) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TransactionCard(
                          title: tx.receiverVpa,
                          time: tx.settledAt?.toLocal().toString() ?? 'Pending',
                          amount: '- Rs ${tx.amount.toStringAsFixed(2)}',
                          status: tx.status.name,
                          onTap: () =>
                              Navigator.pushNamed(context, '/details', arguments: tx),
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
                const Text(
                  'Backend Status',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.cloud_done_outlined),
                    title: const Text('Connected to Spring backend'),
                    subtitle: Text(
                      state.status == HomeStatus.error
                          ? 'Last sync error'
                          : 'Offline -> Pending -> Settled flow active',
                    ),
                    trailing: const StatusChip(
                      label: 'Live',
                      type: StatusChipType.success,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String label) {
    return InkWell(
      onTap: () {
        if (label == 'Send') {
          Navigator.pushNamed(context, '/send');
        } else if (label == 'Mesh') {
          Navigator.pushNamed(context, '/mesh-debug');
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
