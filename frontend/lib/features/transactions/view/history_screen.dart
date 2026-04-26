import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shared/components/app_cards.dart';
import '../../../shared/components/app_chips.dart';
import '../../../shared/components/app_inputs.dart';
import '../../../shared/components/mesh_app_bar.dart';
import '../bloc/transactions_bloc.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.showAppBar ? const MeshAppBar(title: 'History') : null,
      body: BlocBuilder<TransactionsBloc, TransactionsState>(
        builder: (context, state) {
          if (state.status == TransactionsStatus.loading &&
              state.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == TransactionsStatus.error &&
              state.transactions.isEmpty) {
            return Center(child: Text('Failed to load transactions: ${state.error}'));
          }
          final all = state.transactions;
          final query = _searchController.text.trim().toLowerCase();
          final filtered = all.where((tx) {
            if (query.isEmpty) {
              return true;
            }
            return tx.receiverVpa.toLowerCase().contains(query) ||
                tx.senderVpa.toLowerCase().contains(query) ||
                tx.packetHash.toLowerCase().contains(query);
          }).toList();

          return ListView(
            shrinkWrap: true,
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              AppTextInput(
                controller: _searchController,
                hint: 'Search by name / UPI / packet hash',
                prefixIcon: Icons.search_rounded,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  const StatusChip(
                    label: 'API /api/transactions',
                    type: StatusChipType.pending,
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        context.read<TransactionsBloc>().add(TransactionsLoad()),
                    child: const Text('Refresh'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                const Card(child: ListTile(title: Text('No transactions found'))),
              ...filtered.map(
                (tx) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TransactionCard(
                    title: tx.receiverVpa,
                    time: tx.settledAt?.toLocal().toString() ?? 'N/A',
                    amount: '- Rs ${tx.amount.toStringAsFixed(2)}',
                    status: tx.status.name,
                    onTap: () =>
                        Navigator.pushNamed(context, '/details', arguments: tx),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
